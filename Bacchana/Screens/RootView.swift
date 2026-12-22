import SwiftUI

struct RootView: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// The new screen comes from the right when going deeper, from the left
    /// when going back. The old one only fades: SwiftUI would play its exit
    /// with the direction captured when it appeared.
    private var screenTransition: AnyTransition {
        guard !reduceMotion else { return .opacity }
        return .asymmetric(
            insertion: .offset(x: appState.isGoingBack ? -48 : 48).combined(with: .opacity),
            removal: .opacity
        )
    }

    var body: some View {
        ZStack {
            Theme.Color.background.ignoresSafeArea()

            Group {
                switch appState.route {
                case .welcome:
                    WelcomeView()
                case .hub:
                    HubView()
                case .borderland:
                    BorderlandView()
                case .prompt(let packID):
                    PromptView(packID: packID)
                case .roulette:
                    RouletteView()
                case .tribunal:
                    TribunalView()
                case .auction:
                    AuctionView()
                case .quiz:
                    QuizView()
                case .ranking:
                    RankingView()
                case .wouldYouRather:
                    WouldYouRatherView()
                case .recap:
                    RecapView()
                case .paywall:
                    PaywallView()
                case .settings:
                    SettingsView()
                }
            }
            .transition(screenTransition)
        }
        .animation(.easeInOut(duration: Theme.Motion.base), value: appState.route)
    }
}
