import SwiftUI

/// Port de SplashScreen.kt
struct SplashScreen: View {
    let onAnimationFinished: () -> Void

    private let fullText = "CashPay All"
    @State private var visibleLettersCount = 0
    @State private var glowScale: CGFloat = 0.7
    @State private var glowAlpha: Double = 0.2
    @State private var subtitleAlpha: Double = 0
    @State private var iconFloatY: CGFloat = 0

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: 0x070F22), Color(hex: 0x0A1938), Color(hex: 0x030814)],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            // Radiant ambient glow orbs
            Circle()
                .fill(Toofan.green)
                .frame(width: 320, height: 320)
                .scaleEffect(glowScale)
                .opacity(glowAlpha * 0.45)
                .blur(radius: 80)

            Circle()
                .fill(Color(hex: 0x38BDF8))
                .frame(width: 240, height: 240)
                .offset(y: -40)
                .scaleEffect(glowScale * 0.9)
                .opacity(glowAlpha * 0.35)
                .blur(radius: 70)

            // Floating finance & transfer badges
            Image(systemName: "arrow.left.arrow.right.circle.fill") // CurrencyExchange
                .resizable().scaledToFit()
                .foregroundColor(Toofan.green)
                .frame(width: 28, height: 28)
                .offset(x: -110, y: iconFloatY - 90)
                .opacity(0.65)

            Image(systemName: "qrcode") // QrCode
                .resizable().scaledToFit()
                .foregroundColor(Color(hex: 0x38BDF8))
                .frame(width: 26, height: 26)
                .offset(x: 115, y: -iconFloatY - 70)
                .opacity(0.65)

            Image(systemName: "paperplane.fill") // Send
                .resizable().scaledToFit()
                .foregroundColor(Color(hex: 0xFBBF24))
                .frame(width: 24, height: 24)
                .offset(x: -95, y: iconFloatY + 110)
                .opacity(0.6)

            Image(systemName: "creditcard.fill") // AccountBalanceWallet
                .resizable().scaledToFit()
                .foregroundColor(Toofan.green)
                .frame(width: 26, height: 26)
                .offset(x: 100, y: -iconFloatY + 115)
                .opacity(0.6)

            // Central content
            VStack(spacing: 0) {
                Image(bundle: "cashpay_logo_white")
                    .resizable().scaledToFit()
                    .frame(height: 64)
                    .padding(.bottom, 12)
                    .accessibilityLabel("CashPay Logo")

                HStack(spacing: 0) {
                    Text(String(fullText.prefix(visibleLettersCount)))
                        .font(.mulish(44, .bold)) // ExtraBold absent: Bold
                        .tracking(2)
                        .foregroundColor(.white)
                    if visibleLettersCount < fullText.count {
                        Text("•")
                            .font(.system(size: 40, weight: .bold))
                            .foregroundColor(Toofan.green)
                            .opacity(glowAlpha)
                    }
                }

                Spacer().frame(height: 14)

                Text("Digital Financial ecosystem")
                    .font(.mulish(15, .semibold))
                    .tracking(0.5)
                    .foregroundColor(Toofan.green)
                    .multilineTextAlignment(.center)
                    .opacity(subtitleAlpha)

                Spacer().frame(height: 6)

                Text("Powered by FINUSECO SA")
                    .font(.mulish(12))
                    .foregroundColor(Color(white: 0.83).opacity(0.7))
                    .opacity(subtitleAlpha)
            }
            .padding(24)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true)) { glowScale = 1.35 }
            withAnimation(.linear(duration: 1.4).repeatForever(autoreverses: true)) { glowAlpha = 0.85 }
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) { iconFloatY = -15 }
        }
        .task {
            try? await Task.sleep(nanoseconds: 400_000_000)
            for i in 1...fullText.count {
                visibleLettersCount = i
                try? await Task.sleep(nanoseconds: 160_000_000)
            }
            withAnimation(.easeInOut(duration: 0.6)) { subtitleAlpha = 1 }
            try? await Task.sleep(nanoseconds: 600_000_000 + 1_200_000_000)
            if !Task.isCancelled { onAnimationFinished() }
        }
    }
}
