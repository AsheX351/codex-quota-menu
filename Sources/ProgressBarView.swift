import AppKit

final class ProgressBarView: NSView {
    var percentage: Int = 0 {
        didSet {
            needsDisplay = true
        }
    }

    var label: String = "" {
        didSet {
            needsDisplay = true
        }
    }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)

        let cornerRadius: CGFloat = 4
        let padding: CGFloat = 4
        let barHeight: CGFloat = 6
        let fontSize: CGFloat = 11

        // Background
        let bgPath = NSBezierPath(
            roundedRect: bounds.insetBy(dx: padding, dy: padding),
            xRadius: cornerRadius,
            yRadius: cornerRadius
        )
        NSColor(white: 0.2, alpha: 1).setFill()
        bgPath.fill()

        // Progress bar
        let percentage = min(max(0, self.percentage), 100)
        let barWidth = (bounds.width - 2 * padding) * CGFloat(percentage) / 100
        let barRect = NSRect(
            x: padding,
            y: padding,
            width: barWidth,
            height: barHeight
        )
        let barPath = NSBezierPath(
            roundedRect: barRect,
            xRadius: cornerRadius,
            yRadius: cornerRadius
        )
        let barColor = colorForPercentage(percentage)
        barColor.setFill()
        barPath.fill()

        // Border
        bgPath.lineWidth = 1
        NSColor(white: 0.4, alpha: 0.5).setStroke()
        bgPath.stroke()

        // Text: label and percentage
        let textAttributes: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: fontSize),
            .foregroundColor: NSColor.white
        ]
        let textString = "\(label) \(percentage)%"
        let textSize = (textString as NSString).size(withAttributes: textAttributes)
        let textOrigin = NSPoint(
            x: bounds.midX - textSize.width / 2,
            y: bounds.midY - textSize.height / 2 + barHeight + 2
        )
        (textString as NSString).draw(at: textOrigin, withAttributes: textAttributes)
    }

    private func colorForPercentage(_ percentage: Int) -> NSColor {
        if percentage >= 80 {
            return NSColor(red: 1, green: 0.2, blue: 0.2, alpha: 1)  // Red
        } else if percentage >= 50 {
            return NSColor(red: 1, green: 0.8, blue: 0.2, alpha: 1)  // Yellow
        } else {
            return NSColor(red: 0.2, green: 0.8, blue: 0.2, alpha: 1) // Green
        }
    }
}
