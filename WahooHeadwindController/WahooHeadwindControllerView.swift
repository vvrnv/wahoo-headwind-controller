import AppKit
import SwiftUI

struct WahooHeadwindControllerView: View {
    @EnvironmentObject private var ble: HeadwindBLEManager
    @State private var launchAtLogin = LaunchAtLoginManager.isEnabled

    private let presets = [25, 50, 75, 100]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            header
            connectionRow
            Divider()
            powerToggle
            presetRow
            speedSlider
            Divider()
            launchAtLoginToggle
            quitRow
        }
        .padding(16)
        .frame(width: 280)
        .onAppear {
            refreshLaunchAtLoginState()
        }
    }

    private var launchAtLoginToggle: some View {
        VStack(alignment: .leading, spacing: 4) {
            settingsToggle(
                title: "Launch at login",
                systemImage: "arrow.up.circle",
                isOn: Binding(
                    get: { launchAtLogin },
                    set: { enabled in
                        LaunchAtLoginManager.setEnabled(enabled)
                        refreshLaunchAtLoginState()
                    }
                )
            )

            if let hint = LaunchAtLoginManager.approvalHint {
                Text(hint)
                    .font(.caption2)
                    .foregroundStyle(.orange)
            }
        }
    }

    private func settingsToggle(
        title: String,
        systemImage: String,
        isOn: Binding<Bool>,
        disabled: Bool = false
    ) -> some View {
        HStack {
            Label(title, systemImage: systemImage)
            Spacer()
            Toggle("", isOn: isOn)
                .labelsHidden()
                .toggleStyle(.switch)
                .disabled(disabled)
        }
    }

    private func refreshLaunchAtLoginState() {
        launchAtLogin = LaunchAtLoginManager.isEnabled
    }

    private var quitRow: some View {
        Button("Quit") {
            ble.disconnect {
                NSApplication.shared.terminate(nil)
            }
        }
        .buttonStyle(.bordered)
        .frame(maxWidth: .infinity)
        .keyboardShortcut("q", modifiers: .command)
    }

    private var header: some View {
        HStack(spacing: 10) {
            Image(systemName: "wind")
                .font(.title2)
                .foregroundStyle(.cyan)
            VStack(alignment: .leading, spacing: 2) {
                Text("Wahoo Headwind")
                    .font(.headline)
                Text(ble.statusText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
    }

    private var connectionRow: some View {
        HStack(spacing: 8) {
            if ble.connectionState == .connected {
                Button("Disconnect") {
                    ble.disconnect()
                }
                .buttonStyle(.bordered)
            } else {
                Button("Connect") {
                    ble.connect()
                }
                .buttonStyle(.borderedProminent)
                .tint(.black)
                .disabled(ble.connectionState == .scanning || ble.connectionState == .connecting)
            }
        }
    }

    private var powerToggle: some View {
        settingsToggle(
            title: "On/Off",
            systemImage: "power",
            isOn: Binding(
                get: { ble.isOn },
                set: { isOn in
                    if isOn {
                        ble.turnOn()
                    } else {
                        ble.turnOff()
                    }
                }
            ),
            disabled: ble.connectionState != .connected
        )
    }

    private var presetRow: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Quick presets")
                .font(.caption)
                .foregroundStyle(.secondary)
            HStack(spacing: 6) {
                ForEach(presets, id: \.self) { value in
                    Button("\(value)%") {
                        ble.applyPreset(value)
                    }
                    .buttonStyle(.bordered)
                    .disabled(ble.connectionState != .connected)
                }
            }
        }
    }

    private var speedSlider: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("Speed")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(ble.targetSpeed)%")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
            Slider(
                value: Binding(
                    get: { Double(ble.targetSpeed) },
                    set: { ble.setSpeed(Int($0.rounded())) }
                ),
                in: 1...100,
                step: 1
            )
            .disabled(ble.connectionState != .connected)
        }
    }
}
