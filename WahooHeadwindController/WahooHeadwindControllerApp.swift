import SwiftUI

@main
struct WahooHeadwindControllerApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var ble = HeadwindBLEManager()

    var body: some Scene {
        MenuBarExtra {
            WahooHeadwindControllerView()
                .environmentObject(ble)
        } label: {
            Label("Headwind", systemImage: ble.statusIcon)
        }
        .menuBarExtraStyle(.window)
    }
}
