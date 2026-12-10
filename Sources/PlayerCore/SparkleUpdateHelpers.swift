import Foundation

/// Ensures Sparkle SPUUserDriver reply and cancellation closures are invoked at most once.
public final class SparkleReplyCoordinator<Choice>: @unchecked Sendable {
    private let lock = NSLock()
    private var handler: ((Choice) -> Void)?
    private var cancellation: (() -> Void)?

    public init() {}

    public func setHandler(_ handler: @escaping (Choice) -> Void) {
        lock.lock()
        self.handler = handler
        lock.unlock()
    }

    public func setCancellation(_ cancellation: @escaping () -> Void) {
        lock.lock()
        self.cancellation = cancellation
        lock.unlock()
    }

    @discardableResult
    public func respond(_ choice: Choice) -> Bool {
        lock.lock()
        let pending = handler
        handler = nil
        lock.unlock()
        guard let pending else { return false }
        pending(choice)
        return true
    }

    @discardableResult
    public func cancel() -> Bool {
        lock.lock()
        let pending = cancellation
        cancellation = nil
        lock.unlock()
        guard let pending else { return false }
        pending()
        return true
    }

    public func clear() {
        lock.lock()
        handler = nil
        cancellation = nil
        lock.unlock()
    }
}

/// Normalizes embedded HTML release notes from Sparkle appcast items into clean readable text.
public enum SparkleReleaseNotesFormatter {
    public static func normalize(_ raw: String?) -> String {
        guard var text = raw?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty else {
            return ""
        }
        let blockReplacements: [(String, String)] = [
            (#"(?i)<\s*br\s*/?\s*>"#, "\n"),
            (#"(?i)</\s*p\s*>"#, "\n\n"),
            (#"(?i)<\s*p\b[^>]*>"#, ""),
            (#"(?i)</\s*h[1-6]\s*>"#, "\n\n"),
            (#"(?i)<\s*h[1-6]\b[^>]*>"#, "\n"),
            (#"(?i)<\s*li\b[^>]*>"#, "• "),
            (#"(?i)</\s*li\s*>"#, "\n"),
            (#"(?i)</?\s*(ul|ol|div|section|article|header|footer|body|html)\b[^>]*>"#, "\n"),
            (#"<[^>]+>"#, "")
        ]
        for (pattern, replacement) in blockReplacements {
            if let regex = try? NSRegularExpression(pattern: pattern) {
                let range = NSRange(text.startIndex..., in: text)
                text = regex.stringByReplacingMatches(in: text, range: range, withTemplate: replacement)
            }
        }
        let entities: [(String, String)] = [
            ("&amp;", "&"),
            ("&lt;", "<"),
            ("&gt;", ">"),
            ("&quot;", "\""),
            ("&#39;", "'"),
            ("&apos;", "'"),
            ("&nbsp;", " "),
            ("&mdash;", "—"),
            ("&ndash;", "–"),
            ("&hellip;", "…")
        ]
        for (entity, decoded) in entities {
            text = text.replacingOccurrences(of: entity, with: decoded)
        }
        let lines = text.components(separatedBy: .newlines).map { $0.trimmingCharacters(in: .whitespaces) }
        var collapsed: [String] = []
        var previousBlank = false
        for line in lines {
            if line.isEmpty {
                if !previousBlank && !collapsed.isEmpty {
                    collapsed.append("")
                }
                previousBlank = true
            } else {
                collapsed.append(line)
                previousBlank = false
            }
        }
        return collapsed.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

public enum SparkleFeedConfiguration {
    public static func resolvedFeedURL(environment: [String: String], bundleFeedURL: String?) -> String? {
        if let override = environment["LOLA_UPDATE_FEED"]?.trimmingCharacters(in: .whitespacesAndNewlines),
           !override.isEmpty {
            return override
        }
        if let bundled = bundleFeedURL?.trimmingCharacters(in: .whitespacesAndNewlines),
           !bundled.isEmpty {
            return bundled
        }
        return nil
    }

    public static func hasConfiguredPublicKey(_ key: String?) -> Bool {
        guard let key else { return false }
        return !key.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}

public enum UpdateCheckInterval: String, CaseIterable, Codable, Sendable {
    case daily = "Daily"
    case weekly = "Weekly"
    case monthly = "Monthly"

    public var seconds: TimeInterval {
        switch self {
        case .daily: 24 * 60 * 60
        case .weekly: 7 * 24 * 60 * 60
        case .monthly: 30 * 24 * 60 * 60
        }
    }

    public init(rawOrDefault value: String?) {
        if let value, let parsed = Self(rawValue: value) {
            self = parsed
        } else {
            self = .daily
        }
    }
}
