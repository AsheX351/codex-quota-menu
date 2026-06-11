import AppKit
import Foundation

@MainActor
final class TouchBarController: NSResponder {
    private let fiveHourIdentifier = NSTouchBarItem.Identifier("com.codex.quota.5hour")
    private let weeklyIdentifier = NSTouchBarItem.Identifier("com.codex.quota.weekly")
    private var currentQuota: QuotaData?

    override func awakeFromNib() {
        super.awakeFromNib()
        setupTouchBar()
    }

    private func setupTouchBar() {
        // Touch Bar will be set up when quota data is available
    }

    func updateQuota(_ quota: QuotaData) {
        currentQuota = quota
        touchBar = nil  // Force Touch Bar refresh
    }
}

extension TouchBarController: NSTouchBarDelegate {
    override var touchBar: NSTouchBar? {
        get {
            let touchBar = NSTouchBar()
            touchBar.delegate = self
            touchBar.defaultItemIdentifiers = [fiveHourIdentifier, weeklyIdentifier]
            return touchBar
        }
        set {}
    }

    func touchBar(_ touchBar: NSTouchBar, makeItemForIdentifier identifier: NSTouchBarItem.Identifier) -> NSTouchBarItem? {
        guard let quota = currentQuota else { return nil }

        if identifier == fiveHourIdentifier {
            return createProgressItem(identifier: identifier, title: "5h", remaining: quota.fiveHourRemaining)
        } else if identifier == weeklyIdentifier {
            return createProgressItem(identifier: identifier, title: "Week", remaining: quota.weeklyRemaining)
        }

        return nil
    }

    private func createProgressItem(identifier: NSTouchBarItem.Identifier, title: String, remaining: Int) -> NSTouchBarItem {
        let item = NSCustomTouchBarItem(identifier: identifier)
        let stack = NSStackView()
        stack.orientation = .horizontal
        stack.spacing = 8

        // Title label
        let titleLabel = NSTextField(labelWithString: title)
        titleLabel.font = NSFont.systemFont(ofSize: 13)
        titleLabel.textColor = NSColor.white
        stack.addArrangedSubview(titleLabel)

        // Progress bar
        let progress = NSProgressIndicator()
        progress.minValue = 0
        progress.maxValue = 100
        progress.doubleValue = Double(remaining)
        progress.widthAnchor.constraint(equalToConstant: 60).isActive = true
        stack.addArrangedSubview(progress)

        // Percentage label
        let percentLabel = NSTextField(labelWithString: "\(remaining)%")
        percentLabel.font = NSFont.systemFont(ofSize: 13)
        percentLabel.textColor = NSColor.white
        percentLabel.widthAnchor.constraint(equalToConstant: 30).isActive = true
        stack.addArrangedSubview(percentLabel)

        item.view = stack
        return item
    }
}
