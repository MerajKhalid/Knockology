// Views/SplashView.swift
import SwiftUI

/// Continues the system launch screen: the ball flies into the first O of
/// "Knockology", then the splash fades to show the app. The logo must stay the
/// same size and position as in the launch screen (see Knockology-Info.plist).
struct SplashView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var hasLanded = false
    @State private var isFinished = false
    
    /// Center of the first O, measured from the center of the logo.
    private let ballPosition = CGSize(width: -65.5, height: 37.5)
    
    var body: some View {
        if !isFinished {
            ZStack {
                Color.launchBackground
                
                Image(decorative: "LaunchLogo")
                    .overlay {
                        ball
                    }
            }
            .ignoresSafeArea()
            .allowsHitTesting(false)
            .accessibilityHidden(true)
            .transition(.opacity)
            .onAppear(perform: play)
        }
    }
    
    // Different curves for each direction bend the flight into an arc.
    private var ball: some View {
        Image(decorative: "LaunchBall")
            .rotationEffect(.degrees(hasLanded ? 0 : -300))
            .offset(x: hasLanded ? 0 : 230)
            .animation(flight(.easeOut), value: hasLanded)
            .offset(y: hasLanded ? 0 : -420)
            .animation(flight(.easeIn), value: hasLanded)
            .offset(ballPosition)
    }
    
    private func flight(_ curve: UnitCurve) -> Animation? {
        reduceMotion ? nil : .timingCurve(curve, duration: 0.7)
    }
    
    private func play() {
        withAnimation(.linear(duration: 0.7)) {
            hasLanded = true
        } completion: {
            withAnimation(.easeOut(duration: 0.25).delay(0.2)) {
                isFinished = true
            }
        }
    }
}

#Preview {
    SplashView()
}
