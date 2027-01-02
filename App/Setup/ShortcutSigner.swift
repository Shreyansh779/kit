import Foundation

/// iPhones only add signed shortcuts. Shortcuty, a free service, has Apple sign them, and Apple keeps a public copy on iCloud.
/// How it wants to be asked: https://github.com/Shortcuty/Signing-Server-API-Documentation
enum ShortcutSigner {
    /// The iCloud page that adds the shortcut.
    static func page(for shortcut: Shortcut) async throws -> URL {
        #if DEBUG
        // Robots take the pictures, and they leave the service alone.
        if Demo.isOn { throw URLError(.notConnectedToInternet) }
        #endif
        let file = try shortcut.file(for: Bundle.main.bundleIdentifier ?? "", watching: UPIApp.all.filter(shortcut.watches).map(\.entry))
        let signed = try await sign(file, named: shortcut.name)
        guard let number = Shortcut.number(in: signed) else { throw URLError(.cannotParseResponse) }
        // Shortcuts adds Apple's copy, so that is the one to compare.
        let record = try await load(request("https://www.icloud.com/shortcuts/api/records/\(number)")).data
        let copy = try await load(request(JSONDecoder().decode(SharedShortcut.self, from: record).address)).data
        guard try Shortcut.parts(in: copy) == Shortcut.parts(in: file) else { throw URLError(.cannotParseResponse) }
        return try url("https://www.icloud.com/shortcuts/\(number)")
    }

    private static func sign(_ file: Data, named name: String) async throws -> Data {
        var order = try request("https://sign.shortcuty.app/api/v1/sign")
        order.httpMethod = "POST"
        order.httpBody = file
        order.setValue("application/octet-stream", forHTTPHeaderField: "Content-Type")
        order.setValue("\(name).shortcut", forHTTPHeaderField: "X-Filename")
        var answer = try await load(order)
        // It can be busy at first. Its own program waits just as long, and gives up after the third time too.
        for pause in [2, 4] where [403, 429, 502, 503, 504].contains(answer.code) {
            try await Task.sleep(for: .seconds(pause))
            answer = try await load(order)
        }
        guard answer.code == 200 else { throw URLError(.init(rawValue: answer.code)) }
        return answer.data
    }

    private static func load(_ request: URLRequest) async throws -> (data: Data, code: Int) {
        let (data, response) = try await URLSession.shared.data(for: request)
        return (data, (response as? HTTPURLResponse)?.statusCode ?? 0)
    }

    private static func request(_ address: String) throws -> URLRequest { URLRequest(url: try url(address)) }

    private static func url(_ address: String) throws -> URL {
        guard let url = URL(string: address) else { throw URLError(.badURL) }
        return url
    }
}
