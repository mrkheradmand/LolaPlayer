import Testing
@testable import PlayerCore

struct AudioAmplificationTests {
    @Test func clampsAndRoundsToTenPercentStepsBetween100And200() {
        #expect(AudioAmplification.clamped(.nan) == 100)
        #expect(AudioAmplification.clamped(50) == 100)
        #expect(AudioAmplification.clamped(104) == 100)
        #expect(AudioAmplification.clamped(106) == 110)
        #expect(AudioAmplification.clamped(145) == 150)
        #expect(AudioAmplification.clamped(240) == 200)
    }

    @Test func stepsByTenPercentAndReportsIncrease() {
        var level = AudioAmplification.minimumPercent
        level = AudioAmplification.stepped(from: level, deltaSteps: 1)
        #expect(level == 110)
        #expect(AudioAmplification.boostPercent(for: level) == 10)
        #expect(AudioAmplification.increaseSummary(for: level) == "+10% (110%)")

        level = AudioAmplification.stepped(from: 190, deltaSteps: 3)
        #expect(level == 200)
        #expect(AudioAmplification.boostPercent(for: level) == 100)
        #expect(AudioAmplification.increaseSummary(for: level) == "+100% (200%)")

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

        let filter200 = AudioAmplification.mpvFilter(for: 250)
        #expect(filter200.contains("volume=volume=2.00:precision=float"))
    }
}
