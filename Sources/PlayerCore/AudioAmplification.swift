import Foundation

public enum AudioAmplification {
    public static let minimumPercent = 100
    public static let maximumPercent = 250
    public static let stepPercent = 10

    /// Clamp an amplification percentage to 100...250% in 10% increments.
    public static func clamped(_ percent: Double) -> Int {
        guard percent.isFinite else { return minimumPercent }
        let bounded = min(max(percent, Double(minimumPercent)), Double(maximumPercent))
        let steps = ((bounded - Double(minimumPercent)) / Double(stepPercent)).rounded()
        return minimumPercent + Int(steps) * stepPercent
    }

    public static func stepped(from percent: Int, deltaSteps: Int) -> Int {
        clamped(Double(clamped(Double(percent)) + deltaSteps * stepPercent))
    }

    public static func boostPercent(for percent: Int) -> Int {
        max(0, clamped(Double(percent)) - minimumPercent)
    }

    public static func increaseSummary(for percent: Int) -> String {
        let level = clamped(Double(percent))
        let boost = boostPercent(for: level)
        return "+\(boost)% (\(level)%)"
    }

    /// Build a speaker-safe FFmpeg filter chain for mpv when amplification exceeds 100%.
    /// Uses 32-bit float gain, gentle dynamic compression, and a 0.95 (-0.45 dBFS) lookahead
    /// peak limiter so boosted audio never hard-clips into laptop speakers.
    public static func mpvFilter(for percent: Int) -> String {
        let level = clamped(Double(percent))
        guard level > minimumPercent else { return "" }
        let gain = String(format: "%.2f", locale: Locale(identifier: "en_US_POSIX"), Double(level) / 100.0)
        return "lavfi=[volume=volume=\(gain):precision=float,acompressor=threshold=0.5:ratio=3:attack=10:release=120:knee=4:makeup=1,alimiter=limit=0.95:attack=5:release=50:level=0:asc=1]"
    }
}
