import Testing
@testable import PlayerCore

struct AudioAmplificationTests {
    @Test func clampsAndRoundsToTenPercentStepsBetween100And250() {
        #expect(AudioAmplification.clamped(.nan) == 100)
        #expect(AudioAmplification.clamped(50) == 100)
        #expect(AudioAmplification.clamped(104) == 100)
        #expect(AudioAmplification.clamped(106) == 110)
        #expect(AudioAmplification.clamped(145) == 150)
        #expect(AudioAmplification.clamped(244) == 240)
        #expect(AudioAmplification.clamped(290) == 250)
    }

    @Test func stepsByTenPercentAndReportsIncrease() {
        var level = AudioAmplification.minimumPercent
        level = AudioAmplification.stepped(from: level, deltaSteps: 1)
        #expect(level == 110)
        #expect(AudioAmplification.boostPercent(for: level) == 10)
        #expect(AudioAmplification.increaseSummary(for: level) == "+10% (110%)")

        level = AudioAmplification.stepped(from: 240, deltaSteps: 3)
        #expect(level == 250)
        #expect(AudioAmplification.boostPercent(for: level) == 150)
        #expect(AudioAmplification.increaseSummary(for: level) == "+150% (250%)")

        level = AudioAmplification.stepped(from: 100, deltaSteps: -1)
        #expect(level == 100)
        #expect(AudioAmplification.boostPercent(for: level) == 0)
        #expect(AudioAmplification.increaseSummary(for: level) == "+0% (100%)")
    }

    @Test func buildsSpeakerSafeLimiterFilterOnlyAboveNormalVolume() {
        #expect(AudioAmplification.mpvFilter(for: 100).isEmpty)
        let filter150 = AudioAmplification.mpvFilter(for: 150)
        #expect(filter150.contains("volume=volume=1.50:precision=float"))
        #expect(filter150.contains("acompressor="))
        #expect(filter150.contains("alimiter=limit=0.95:"))
        #expect(filter150.contains("level=0"))

        let filter250 = AudioAmplification.mpvFilter(for: 300)
        #expect(filter250.contains("volume=volume=2.50:precision=float"))
    }
}
