import AppKit
import Foundation

@MainActor
final class MenuBarController {
    private var statusItem: NSStatusItem?
    private var codexClient: CodexClient?
    private var currentQuota: QuotaData?
    private var progressView: ProgressBarView?

    init() {
        codexClient = CodexClient()
    }

    func setupMenuBar() {
        let statusBar = NSStatusBar.system
        statusItem = statusBar.statusItem(withLength: NSStatusItem.variableLength)

        guard let button = statusItem?.button else { return }
        button.title = "Codex"
        button.image = NSImage(systemSymbolName: "bolt.fill", accessibilityDescription: "Codex")
        button.image?.isTemplate = true

        let menu = NSMenu()
        menu.delegate = self

        let refreshItem = NSMenuItem(title: "Refresh Now", action: #selector(refreshNow), keyEquivalent: "r")
        refreshItem.target = self
        menu.addItem(refreshItem)

        menu.addItem(NSMenuItem.separator())

        let infoItem = NSMenuItem(title: "Loading...", action: nil, keyEquivalent: "")
        infoItem.isEnabled = false
        menu.addItem(infoItem)

        menu.addItem(NSMenuItem.separator())

        let quitItem = NSMenuItem(title: "Quit", action: #selector(quitApp), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)

        statusItem?.menu = menu
    }

    func refresh() async {
        do {
            guard let client = codexClient else { return }
            currentQuota = try await client.getRateLimits()
            updateMenuBar()
        } catch {
            print("Failed to fetch quota: \(error)")
            updateMenuBarError()
        }
    }

    private func updateMenuBar() {
        guard let quota = currentQuota, let menu = statusItem?.menu else { return }

        // Update button title with usage percentage
        if let button = statusItem?.button {
            button.title = "Codex \(quota.weeklyRemaining)%"
        }

        // Update menu info item
        if let infoItem = menu.item(at: 2) {
            infoItem.title = formatMenuInfo(quota)
        }
    }

    private func updateMenuBarError() {
        if let button = statusItem?.button {
            button.title = "Codex ?"
        }
    }

    private func formatMenuInfo(_ quota: QuotaData) -> String {
        let fiveHourInfo = "5h:   \(quota.fiveHourRemaining)% | Reset: \(quota.formatResetTime(quota.fiveHourReset))"
        let weeklyInfo = "Week: \(quota.weeklyRemaining)% | Reset: \(quota.formatResetTime(quota.weeklyReset))"
        return "\(fiveHourInfo)\n\(weeklyInfo)"
    }

    @objc private func refreshNow() {
        Task {
            await refresh()
        }
    }

    @objc private func quitApp() {
        NSApplication.shared.terminate(nil)
    }
}

extension MenuBarController: NSMenuDelegate {
    func menuWillOpen(_ menu: NSMenu) {}
}
