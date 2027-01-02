import Foundation

/// iPhones only add signed shortcuts. Shortcuty, a free service, has Apple sign them, and Apple keeps a public copy on iCloud.
/// How it wants to be asked: https://github.com/Shortcuty/Signing-Server-API-Documentation
enum ShortcutSigner {
    /// The signed file. Shortcuts takes the shortcut's name from it. On iCloud, this service calls every shortcut "input".
    static func file(for shortcut: Shortcut) async throws -> URL {
        #if DEBUG
        // Robots take the pictures, and they leave the service alone.
        if Demo.isOn { throw URLError(.notConnectedToInternet) }
        #endif
        let file = URL.temporaryDirectory.appending(path: "\(shortcut.name).shortcut")
        let made = try shortcut.file(for: Bundle.main.bundleIdentifier ?? "", watching: UPIApp.all.filter(shortcut.watches).map(\.entry))
        try await sign(made, named: file.lastPathComponent).write(to: file)
        guard try Shortcut.parts(in: Shortcut.contents(ofSigned: file)) == Shortcut.parts(in: made) else { throw URLError(.cannotParseResponse) }
        return file
    }

    private static func sign(_ file: Data, named name: String) async throws -> Data {
        guard let url = URL(string: "https://sign.shortcuty.app/api/v1/sign") else { throw URLError(.badURL) }
        // It took 24 seconds in January 2027, and its own examples wait for three minutes.
        var order = URLRequest(url: url, timeoutInterval: 180)
        order.httpMethod = "POST"
        order.httpBody = file
        order.setValue("application/octet-stream", forHTTPHeaderField: "Content-Type")
        order.setValue(name, forHTTPHeaderField: "X-Filename")
        var answer = try await load(order)
        // It can be busy at first. Its own program waits just as long, and gives up after the third time too.
        for pause in [2, 4] where [403, 429, 502, 503, 504].contains(answer.code) {
            try await Task.sleep(for: .seconds(pause))
            answer = try await load(order)
        }
        guard answer.code == 200 else { throw URLError(.init(rawValue: answer.code)) }
        return answer.data
    }

    private static func load(_ order: URLRequest) async throws -> (data: Data, code: Int) {
        let (data, response) = try await URLSession.shared.data(for: order)
        return (data, (response as? HTTPURLResponse)?.statusCode ?? 0)
    }
}
