import Testing
@testable import PlayerCore

struct SparkleUpdateHelpersTests {
    @Test func replyCoordinatorInvokesChoiceAndCancelAtMostOnce() {
        let coordinator = SparkleReplyCoordinator<String>()
        var choices: [String] = []
        var cancels = 0

        coordinator.setHandler { choices.append($0) }
        coordinator.setCancellation { cancels += 1 }

        #expect(coordinator.respond("install"))
        #expect(!coordinator.respond("dismiss"))
        #expect(choices == ["install"])

        #expect(coordinator.cancel())
        #expect(!coordinator.cancel())
        #expect(cancels == 1)
    }

    @Test func releaseNotesFormatterNormalizesHTML() {
        let html = """
        <h2>1.27.0 (build 80)</h2>
        <h3>Added</h3>
        <ul>
          <li>Sparkle 2 binary delta updates &amp; automatic checks.</li>
          <li>In-app update window &mdash; dark themed.</li>
        </ul>
        <p>Enjoy &lt;Lola Player&gt;!</p>
        """
        let normalized = SparkleReleaseNotesFormatter.normalize(html)
        #expect(normalized.contains("1.27.0 (build 80)"))
        #expect(normalized.contains("• Sparkle 2 binary delta updates & automatic checks."))
        #expect(normalized.contains("• In-app update window — dark themed."))
        #expect(normalized.contains("Enjoy <Lola Player>!"))
        #expect(!normalized.contains("<li>"))
        #expect(!normalized.contains("&amp;"))
    }

    @Test func feedConfigurationPrefersEnvironmentOverrideAndValidatesKey() {
        #expect(
            SparkleFeedConfiguration.resolvedFeedURL(
                environment: ["LOLA_UPDATE_FEED": "http://127.0.0.1:8080/appcast.xml"],
                bundleFeedURL: "https://example.com/appcast.xml"
            ) == "http://127.0.0.1:8080/appcast.xml"
        )
        #expect(
            SparkleFeedConfiguration.resolvedFeedURL(
                environment: [:],
                bundleFeedURL: "https://example.com/appcast.xml"
            ) == "https://example.com/appcast.xml"
        )
        #expect(!SparkleFeedConfiguration.hasConfiguredPublicKey(nil))
        #expect(!SparkleFeedConfiguration.hasConfiguredPublicKey("   "))
        #expect(SparkleFeedConfiguration.hasConfiguredPublicKey("abc123=="))
    }

    @Test func updateCheckIntervalValuesAndFallback() {
        #expect(UpdateCheckInterval.daily.seconds == 86_400)
        #expect(UpdateCheckInterval.weekly.seconds == 604_800)
        #expect(UpdateCheckInterval.monthly.seconds == 2_592_000)
        #expect(UpdateCheckInterval(rawOrDefault: "Weekly") == .weekly)
        #expect(UpdateCheckInterval(rawOrDefault: "Monthly") == .monthly)
        #expect(UpdateCheckInterval(rawOrDefault: nil) == .daily)
        #expect(UpdateCheckInterval(rawOrDefault: "Invalid") == .daily)
    }
}
