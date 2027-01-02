import UIKit

/// The UPI apps Kit can look for on the phone. iOS only answers for the links listed in project.yml.
struct UPIApp: Identifiable {
    let name: String
    let link: String

    var id: String { link }

    static let all = [
        UPIApp(name: "Google Pay", link: "tez"), UPIApp(name: "PhonePe", link: "phonepe"), UPIApp(name: "Paytm", link: "paytmmp"),
        UPIApp(name: "BHIM", link: "bhim"), UPIApp(name: "CRED", link: "credpay"), UPIApp(name: "Navi", link: "navipay"),
        UPIApp(name: "super.money", link: "super"), UPIApp(name: "Amazon", link: "amazonpay"), UPIApp(name: "YONO SBI", link: "sbiyono"),
        UPIApp(name: "FamApp", link: "in.fampay.app"), UPIApp(name: "slice", link: "slice-upi"), UPIApp(name: "Kiwi", link: "kiwi"),
        UPIApp(name: "POP", link: "popclubapp"), UPIApp(name: "MobiKwik", link: "mobikwik"), UPIApp(name: "Jupiter", link: "jupiter"),
        UPIApp(name: "PayZapp", link: "payzapp"), UPIApp(name: "Freecharge", link: "freecharge"), UPIApp(name: "Airtel", link: "myairtel"),
    ]

    @MainActor static var installed: [UPIApp] {
        #if DEBUG
        if let apps = Demo.apps { return apps }
        #endif
        return all.filter { app in URL(string: "\(app.link)://").map(UIApplication.shared.canOpenURL) ?? false }
    }
}
