import SwiftUI
import Testing
@testable import WeatherApp

@MainActor
struct ForegroundReloadTests {
    @Test("Becoming active on a cold launch does not reload")
    func activeOnLaunch() {
        let reloadCount = reloadCount(after: [.active])

        #expect(reloadCount == 0)
    }

    @Test("Becoming active after the background reloads once")
    func activeAfterBackground() {
        let reloadCount = reloadCount(after: [.background, .active])

        #expect(reloadCount == 1)
    }

    @Test("Becoming active after the background and inactive reloads once")
    func activeAfterBackgroundAndInactive() {
        let reloadCount = reloadCount(after: [.background, .inactive, .active])

        #expect(reloadCount == 1)
    }

    @Test("Becoming active again without a new background does not reload again")
    func activeTwice() {
        let reloadCount = reloadCount(after: [.background, .active, .inactive, .active])

        #expect(reloadCount == 1)
    }

    @Test("Each return from the background reloads")
    func backgroundTwice() {
        let reloadCount = reloadCount(after: [.background, .active, .background, .active])

        #expect(reloadCount == 2)
    }

    @Test("Becoming inactive alone does not reload")
    func inactiveOnly() {
        let reloadCount = reloadCount(after: [.inactive, .active])

        #expect(reloadCount == 0)
    }

    private func reloadCount(after phases: [ScenePhase]) -> Int {
        var foregroundReload = ForegroundReload()
        var reloadCount = 0
        for phase in phases {
            foregroundReload.handle(phase) { reloadCount += 1 }
        }
        return reloadCount
    }
}
