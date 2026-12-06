import CoreGraphics
import Testing
@testable import PlayerCore

struct SeekBarAutoHideTests {
    @Test func hidesWhenStationaryEvenOverPlayer() {
        var tracker = SeekBarAutoHide(timeout: 5)
        let inside = CGPoint(x: 200, y: 200)
        tracker.reset(at: 0, pointerLocation: inside)
        #expect(!tracker.isHidden)

        tracker.update(pointerLocation: inside, overPlayer: true, at: 4.9)
        #expect(!tracker.isHidden)
        tracker.update(pointerLocation: inside, overPlayer: true, at: 5.0)
        #expect(tracker.isHidden)
    }

    @Test func movementOutsidePlayerNeverRevealsSeekBar() {
        var tracker = SeekBarAutoHide(timeout: 5)
        let outsideA = CGPoint(x: 10, y: 10)
        let outsideB = CGPoint(x: 40, y: 25)
        let outsideC = CGPoint(x: 80, y: 50)
        tracker.reset(at: 0, pointerLocation: outsideA)

        // Moving outside does not reset the initial countdown.
        tracker.update(pointerLocation: outsideB, overPlayer: false, at: 3.0)
        #expect(!tracker.isHidden)
        tracker.update(pointerLocation: outsideC, overPlayer: false, at: 5.0)
        #expect(tracker.isHidden)

        // Continued movement outside while hidden keeps it hidden.
        tracker.update(pointerLocation: outsideA, overPlayer: false, at: 6.0)
        #expect(tracker.isHidden)
        tracker.update(pointerLocation: outsideB, overPlayer: false, at: 7.0)
        #expect(tracker.isHidden)
    }

    @Test func movementOverPlayerRevealsSeekBarAndResetsDeadline() {
        var tracker = SeekBarAutoHide(timeout: 5)
        let outside = CGPoint(x: 10, y: 10)
        let insideA = CGPoint(x: 200, y: 200)
        let insideB = CGPoint(x: 215, y: 204)
        tracker.reset(at: 0, pointerLocation: outside)

        tracker.update(pointerLocation: outside, overPlayer: false, at: 5.0)
        #expect(tracker.isHidden)
        tracker.update(pointerLocation: insideA, overPlayer: true, at: 6.0)
        #expect(!tracker.isHidden)
        tracker.update(pointerLocation: insideA, overPlayer: true, at: 9.0)
        #expect(!tracker.isHidden)
        tracker.update(pointerLocation: insideB, overPlayer: true, at: 9.5)
        #expect(!tracker.isHidden)
        tracker.update(pointerLocation: insideB, overPlayer: true, at: 14.0)
        #expect(!tracker.isHidden)
        tracker.update(pointerLocation: insideB, overPlayer: true, at: 14.5)
        #expect(tracker.isHidden)
    }

    @Test func slowAccumulatedMovementOverPlayerRevealsSeekBar() {
        var tracker = SeekBarAutoHide(timeout: 5, movementThreshold: 0.5)
        tracker.reset(at: 0, pointerLocation: CGPoint(x: 100, y: 100))
        tracker.update(pointerLocation: CGPoint(x: 100, y: 100), overPlayer: true, at: 5.0)
        #expect(tracker.isHidden)

        // 0.3pt per tick accumulates to 0.6pt >= 0.5pt and reveals.
        tracker.update(pointerLocation: CGPoint(x: 100.3, y: 100), overPlayer: true, at: 5.1)
        #expect(tracker.isHidden)
        tracker.update(pointerLocation: CGPoint(x: 100.6, y: 100), overPlayer: true, at: 5.2)
        #expect(!tracker.isHidden)
    }

    @Test func keepVisiblePreventsHidingDuringScrubbing() {
        var tracker = SeekBarAutoHide(timeout: 5)
        let inside = CGPoint(x: 200, y: 200)
        tracker.reset(at: 0, pointerLocation: inside)

        tracker.update(pointerLocation: inside, overPlayer: true, at: 10.0, keepVisible: true)
        #expect(!tracker.isHidden)
        tracker.update(pointerLocation: inside, overPlayer: true, at: 14.9, keepVisible: false)
        #expect(!tracker.isHidden)
        tracker.update(pointerLocation: inside, overPlayer: true, at: 15.0, keepVisible: false)
        #expect(tracker.isHidden)
    }
}
