import Foundation

/// A ready-made shortcut. The names in it are Apple's, as Shortcuts writes them into its own files.
extension Shortcut {
    /// The file to have signed. `kit` is the app's own ID, which sideloading can change.
    func file(for kit: String, watching apps: [[String: String]]) throws -> Data {
        let id = UUID().uuidString
        // No conditions: any notification of these apps.
        let anything: [String: Any] = [
            "WFSerializationType": "WFContentPredicateTableTemplate",
            "Value": ["WFActionParameterFilterPrefix": 1, "WFActionParameterFilterTemplates": [String](), "WFContentPredicateBoundedDate": false] as [String: Any],
        ]
        let start: (trigger: String, settings: [String: Any])? = switch self {
        case .paid: nil
        case .received: ("WFNotificationTrigger", ["SelectedApps": apps, "Conditions": anything])
        case .forgot: ("WFAppInFocusTrigger", ["WFSelectedApps": apps, "WFAppState": "closed"])
        }
        let triggers: [[String: Any]] = start.map {
            [["WFTriggerIdentifier": $0.trigger, "WFTriggerUUID": id, "WFTriggerSerializedParameters": $0.settings]]
        } ?? []
        // Puts the Automation switch on the page that adds the shortcut. With an answer filled in, iOS 27 shows it on but leaves it off.
        let question = ["Category": "Trigger", "ParameterKey": "__enabled__", "Text": "Turn this on so Kit can listen.", "TriggerUUID": id]
        let shortcut: [String: Any] = [
            "WFWorkflowActions": steps(for: kit),
            "WFWorkflowTriggers": triggers,
            "WFWorkflowImportQuestions": triggers.isEmpty ? [] : [question],
            "WFWorkflowIcon": ["WFWorkflowIconGlyphNumber": 59511, "WFWorkflowIconStartColor": 4_251_333_119],
            "WFWorkflowClientVersion": "5114.0.8.3",
            "WFWorkflowMinimumClientVersion": 900,
            "WFWorkflowMinimumClientVersionString": "900",
            "WFWorkflowHasShortcutInputVariables": self == .received,
            "WFWorkflowHasOutputFallback": false,
            "WFWorkflowInputContentItemClasses": [String](),
            "WFWorkflowOutputContentItemClasses": [String](),
            "WFWorkflowTypes": [String](),
            "WFQuickActionSurfaces": [String](),
        ]
        return try PropertyListSerialization.data(fromPropertyList: shortcut, format: .binary, options: 0)
    }

    private func steps(for kit: String) -> [[String: Any]] {
        func step(_ action: String, _ inputs: [String: Any] = [:]) -> [String: Any] {
            var inputs = inputs
            inputs["UUID"] = UUID().uuidString
            inputs["AppIntentDescriptor"] = ["AppIntentIdentifier": action, "BundleIdentifier": kit, "Name": "Kit"]
            return ["WFWorkflowActionIdentifier": "\(kit).\(action)", "WFWorkflowActionParameters": inputs]
        }
        switch self {
        case .paid:
            let id = UUID().uuidString
            let screenshot: [String: Any] = [
                "WFSerializationType": "WFTextTokenAttachment",
                "Value": ["Type": "ActionOutput", "OutputUUID": id, "OutputName": "Screenshot"],
            ]
            return [
                ["WFWorkflowActionIdentifier": "is.workflow.actions.takescreenshot", "WFWorkflowActionParameters": ["UUID": id]],
                step("ReadScreenIntent", ["screenshot": screenshot]),
            ]
        case .received:
            // One character stands for the notification.
            let words: [String: Any] = [
                "string": "\u{FFFC}",
                "attachmentsByRange": ["{0, 1}": ["Type": "TriggerOutput", "TriggerIdentifier": "WFNotificationTrigger"]],
            ]
            let message: [String: Any] = ["WFSerializationType": "WFTextTokenString", "Value": words]
            return [step("MoneyInIntent", ["message": message])]
        case .forgot:
            return [step("AskPaymentIntent")]
        }
    }

    /// What a file does: what starts it, its steps and what it asks. A signed copy has to do exactly the same.
    static func parts(in file: Data) throws -> [String] {
        let shortcut = try PropertyListSerialization.propertyList(from: file, format: nil) as? [String: Any] ?? [:]
        return [("WFWorkflowTriggers", "WFTriggerIdentifier"), ("WFWorkflowActions", "WFWorkflowActionIdentifier"), ("WFWorkflowImportQuestions", "ParameterKey")]
            .flatMap { list, name in (shortcut[list] as? [[String: Any]] ?? []).map { $0[name] as? String ?? "" } }
    }

    /// The number at the end of a signed file's iCloud link. Apple writes it into the signature as a name.
    static func number(in signed: Data) -> String? {
        String(decoding: signed.prefix(50_000), as: UTF8.self)
            .firstMatch(of: /\u{6}\u{3}U\u{4}\u{3}\u{C}\u{20}([0-9a-f]{32})/.matchingSemantics(.unicodeScalar))
            .map { String($0.1) }
    }
}
