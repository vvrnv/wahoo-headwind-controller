import ServiceManagement

enum LaunchAtLoginManager {
    static var isEnabled: Bool {
        SMAppService.mainApp.status == .enabled
    }

    /// Shown when macOS requires the user to approve the login item in System Settings.
    static var approvalHint: String? {
        switch SMAppService.mainApp.status {
        case .requiresApproval:
            return "Approve in System Settings → General → Login Items"
        default:
            return nil
        }
    }

    @discardableResult
    static func setEnabled(_ enabled: Bool) -> Bool {
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
            return true
        } catch {
            return false
        }
    }
}
