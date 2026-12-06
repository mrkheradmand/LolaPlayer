import CoreGraphics
import Foundation

/// Controls auto-hiding of the player seek bar based on actual mouse movement over the player window.
public struct SeekBarAutoHide: Sendable {
    public let timeout: TimeInterval
    public let movementThreshold: CGFloat
    public private(set) var isHidden = false
    private var lastPointerLocation: CGPoint?
    private var lastActiveAt: TimeInterval?

    public init(timeout: TimeInterval = 5, movementThreshold: CGFloat = 0.5) {
        self.timeout = timeout
        self.movementThreshold = movementThreshold
    }

    public mutating func reset(at now: TimeInterval, pointerLocation: CGPoint? = nil) {
        isHidden = false
        lastPointerLocation = pointerLocation
        lastActiveAt = now
    }

    public mutating func recordActivityOverPlayer(at now: TimeInterval, pointerLocation: CGPoint? = nil) {
        if let pointerLocation {
            lastPointerLocation = pointerLocation
        }
        lastActiveAt = now
        isHidden = false
    }

    @discardableResult
    public mutating func update(
        pointerLocation: CGPoint,
        overPlayer: Bool,
        at now: TimeInterval,
        keepVisible: Bool = false
    ) -> Bool {
        let moved: Bool
        if let previous = lastPointerLocation {
            let distance = hypot(pointerLocation.x - previous.x, pointerLocation.y - previous.y)
            moved = distance >= movementThreshold
            if moved {
                lastPointerLocation = pointerLocation
            }
        } else {
            lastPointerLocation = pointerLocation
            moved = false
        }

        if keepVisible || (overPlayer && moved) {
            lastActiveAt = now
            isHidden = false
            return isHidden
        }

        if lastActiveAt == nil {
            lastActiveAt = now
        }
        if let lastActiveAt, now - lastActiveAt >= timeout {
            isHidden = true
        }
        return isHidden
    }
}
