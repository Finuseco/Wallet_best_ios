import SwiftUI

/// Port de CountryPickerBottomSheet.kt
struct CountryPickerBottomSheet: View {
    let countries: [CountryDto]
    let selectedCountry: CountryDto
    let searchQuery: String
    let onSearchQueryChange: (String) -> Void
    let onCountrySelected: (CountryDto) -> Void
    let onDismissRequest: () -> Void

    private var filtered: [CountryDto] {
        let q = searchQuery.trimmingCharacters(in: .whitespaces).lowercased()
        if q.isEmpty { return countries }
        return countries.filter {
            $0.name.lowercased().contains(q) || $0.code.lowercased().contains(q) || $0.dialCode.contains(q)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Capsule().fill(Toofan.grey1).frame(width: 40, height: 4)
                .frame(maxWidth: .infinity).padding(.vertical, 12)

            HStack {
                Text("Sélectionnez votre pays").font(.mulish(20, .bold)).foregroundColor(Toofan.mainDark)
                Spacer()
                Button(action: onDismissRequest) {
                    Image(systemName: "xmark").foregroundColor(Toofan.bodyText).frame(width: 40, height: 40)
                }
                .accessibilityLabel("Fermer")
            }
            .padding(.horizontal, 20)

            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass").foregroundColor(Toofan.green)
                TextField("Rechercher un pays, code ou indicatif...",
                          text: Binding(get: { searchQuery }, set: onSearchQueryChange))
                    .font(.mulish(15)).autocorrectionDisabled(true).textInputAutocapitalization(.never)
                if !searchQuery.isEmpty {
                    Button { onSearchQueryChange("") } label: {
                        Image(systemName: "xmark.circle.fill").foregroundColor(Toofan.bodyText)
                    }
                }
            }
            .padding(.horizontal, 12).frame(height: 52)
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Toofan.grey1, lineWidth: 1))
            .padding(.horizontal, 20).padding(.top, 12)

            Text("\(filtered.count) pays configurés")
                .font(.mulish(13)).foregroundColor(Toofan.bodyText)
                .padding(.horizontal, 20).padding(.top, 14).padding(.bottom, 8)

            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(filtered, id: \.code) { country in
                        CountryItemRow(country: country, isSelected: country.code == selectedCountry.code)
                            .onTapGesture { onCountrySelected(country) }
                        Divider().background(Toofan.grey1.opacity(0.4))
                    }
                }
                .padding(.horizontal, 20)
            }
        }
        .background(Toofan.white)
    }
}

private struct CountryItemRow: View {
    let country: CountryDto
    let isSelected: Bool

    var body: some View {
        HStack(spacing: 0) {
            Text(country.flagEmoji).font(.system(size: 26)).padding(.trailing, 14)
            VStack(alignment: .leading, spacing: 2) {
                Text(country.name).font(.mulish(15, isSelected ? .bold : .medium)).foregroundColor(Toofan.mainDark)
                Text(country.code).font(.mulish(12)).foregroundColor(Toofan.bodyText)
            }
            Spacer()
            Text(country.dialCode).font(.mulish(16, .bold))
                .foregroundColor(isSelected ? Toofan.green : Toofan.bodyText).padding(.trailing, 10)
            if isSelected {
                Image(systemName: "checkmark").foregroundColor(Toofan.green).font(.system(size: 16, weight: .bold))
            }
        }
        .padding(.horizontal, 8).padding(.vertical, 14)
        .background(isSelected ? Toofan.green.opacity(0.08) : Color.clear)
        .contentShape(Rectangle())
    }
}
