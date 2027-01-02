import UIKit

/// The UPI apps Kit knows.
struct UPIApp: Identifiable {
    let name: String
    /// Lets iOS say whether it is there, when project.yml lists it too. Nil when nobody knows it.
    var link: String?
    /// Its ID in the App Store.
    let bundle: String
    /// Its maker's number, from the file on the maker's website that iPhones read.
    var team: String?
    /// People open it for other things too, so leaving it says little about a payment.
    var isForMore = false

    var id: String { bundle }

    /// How Shortcuts names it. With a name but no maker, iOS takes whichever app has the nearest name.
    var entry: [String: String] {
        guard let team else { return ["BundleIdentifier": bundle] }
        return ["BundleIdentifier": bundle, "Name": name, "TeamIdentifier": team]
    }

    static let all = [
        UPIApp(name: "Google Pay", link: "tez", bundle: "com.google.paisa", team: "EQHXZ8M8AV"),
        UPIApp(name: "PhonePe", link: "phonepe", bundle: "com.phonepe.PhonePeApp", team: "9GW78CXC2W"),
        UPIApp(name: "Paytm", link: "paytmmp", bundle: "com.one97.paytm", team: "885LR8YVNT"),
        UPIApp(name: "BHIM", link: "bhim", bundle: "in.org.npci.ios.upiapp", team: "7M57MYT9E9"),
        UPIApp(name: "CRED", link: "credpay", bundle: "com.dreamplug.cred", team: "NH8DK39JPV"),
        UPIApp(name: "Navi", link: "navipay", bundle: "com.gonavi.app", team: "ACFH3Y6H8Y"),
        UPIApp(name: "super.money", link: "super", bundle: "money.super.payments", team: "U5F3SYVWZ2"),
        UPIApp(name: "Fave", bundle: "com.pinelabs.faveindia", team: "HCF6CL33AL"),
        UPIApp(name: "Amazon", link: "amazonpay", bundle: "com.amazon.AmazonIN", team: "94KV3E626L", isForMore: true),
        UPIApp(name: "YONO SBI", link: "sbiyono", bundle: "com.sbi.lotusintouch"),
        UPIApp(name: "FamApp", link: "in.fampay.app", bundle: "in.fampay.app", team: "LUQV9R2D43"),
        UPIApp(name: "slice", link: "slice-upi", bundle: "com.tstudents.iOSApp", team: "49R7GUYNUU"),
        UPIApp(name: "Kiwi", link: "kiwi", bundle: "in.kiwi.kiwitpap", team: "H92635489R"),
        UPIApp(name: "POP", link: "popclubapp", bundle: "com.popclub.popclubapp"),
        UPIApp(name: "MobiKwik", link: "mobikwik", bundle: "com.mobikwik", team: "WKLFHL5THF"),
        UPIApp(name: "Jupiter", link: "jupiter", bundle: "money.jupiter", team: "RS4F59ZQG9"),
        UPIApp(name: "PayZapp", link: "payzapp", bundle: "com.hdfcbank.payzapp"),
        UPIApp(name: "Freecharge", link: "freecharge", bundle: "com.freecharge.ios"),
        UPIApp(name: "Airtel", link: "myairtel", bundle: "com.BhartiMobile.myairtel", team: "B5BFPPV872", isForMore: true),
    ]

    @MainActor static var installed: [UPIApp] {
        #if DEBUG
        if let apps = Demo.apps { return apps }
        #endif
        return all.filter { app in app.link.flatMap { URL(string: "\($0)://") }.map(UIApplication.shared.canOpenURL) ?? false }
    }
}
