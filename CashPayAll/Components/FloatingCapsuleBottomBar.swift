import SwiftUI

/// Port de FloatingCapsuleBottomBar.kt : Portefeuille / Historique / (+) / Cartes / Profil.
struct FloatingCapsuleBottomBar: View {
    @Binding var selected: Int
    var onFab: () -> Void = {}

    private let items: [(String, String)] = [
        ("Portefeuille", "wallet.pass.fill"), ("Historique", "clock.arrow.circlepath"),
        ("", ""), ("Cartes", "creditcard.fill"), ("Profil", "person.fill")
    ]

    var body: some View {
        ZStack(alignment: .top) {
            HStack {
                ForEach(items.indices, id: \.self) { i in
                    if i == 2 { Color.clear.frame(maxWidth: .infinity).frame(height: 1) }
                    else {
                        Button { selected = i } label: {
                            VStack(spacing: 4) {
                                Image(systemName: items[i].1).font(.system(size: 18))
                                Text(items[i].0).font(.mulish(11, .medium))
                            }
                            .foregroundColor(selected == i ? Toofan.green : Color(hex: 0x94A3B8))
                            .frame(maxWidth: .infinity)
                        }
                    }
                }
            }
            .padding(.top, 22).padding(.bottom, 14)
            .frame(maxWidth: .infinity)
            .background(UnevenRoundedRectangle(topLeadingRadius: 36, topTrailingRadius: 36).fill(.white)
                .shadow(color: .black.opacity(0.1), radius: 10, y: -2))

            Button(action: onFab) {
                Image(systemName: "plus").font(.system(size: 26, weight: .medium)).foregroundColor(.white)
                    .frame(width: 56, height: 56).background(Circle().fill(DashboardPalette.fab))
                    .shadow(color: DashboardPalette.fab.opacity(0.4), radius: 10, y: 4)
            }
            .offset(y: -28)
        }
        .frame(height: 86, alignment: .top)
        .frame(maxWidth: .infinity)
        .ignoresSafeArea(edges: .bottom)
    }
}
