import SwiftUI

// MARK: - Glossary View

// Searchable, filterable reference for aviation abbreviations and terms
struct GlossaryView: View {
    @State private var searchText = ""
    @State private var selectedCategory: GlossaryCategory? = nil

    private let allCodes = GlossaryDataManager.allCodes

    // SF Symbol icon used in each category section header
    private func icon(for category: GlossaryCategory) -> String {
        switch category {
        case .core: return "airplane.up.forward.app.fill"
        case .navigation: return "location.north.fill"
        case .weather: return "cloud.sun.fill"
        case .aircraft: return "airplane"
        case .airport: return "building.2.fill"
        case .safety: return "shield.checkered"
        }
    }

    // Short display label used on the horizontal filter chips
    private func chipLabel(for category: GlossaryCategory) -> String {
        switch category {
        case .core: return "Flight Rules   "
        case .navigation: return "Navigation"
        case .weather: return "Weather"
        case .aircraft: return "Aircraft"
        case .airport: return "Airport"
        case .safety: return "Safety"
        }
    }

    // Returns only the categories that have at least one matching entry for the current search
    var filteredCategories: [GlossaryCategory] {
        if let sel = selectedCategory {
            return [sel]
        }
        return GlossaryCategory.allCases.filter { category in
            !filter(codes: allCodes, by: category, text: searchText).isEmpty
        }
    }

    var body: some View {
        ZStack {
            backgroundLayer

            VStack(spacing: 0) {
                VStack(spacing: 16) {
                    Spacer().frame(height: 30)

                    HStack(spacing: 10) {
                        Text("Aviation Glossary")
                            .font(.largeTitle.weight(.bold))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.white, AeroTheme.skyBlue],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .accessibilityAddTraits(.isHeader)
                    }
                    .padding(.horizontal, 24)
                    .frame(maxWidth: .infinity, alignment: .leading)

                    HStack(spacing: 12) {
                        Image(systemName: "magnifyingglass")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(AeroTheme.textSecondary)
                            .accessibilityHidden(true)

                        TextField("", text: $searchText, prompt: Text("ILS, Weather…")
                            .foregroundStyle(.gray))
                            .font(.body)
                            .foregroundStyle(.white)
                            .tint(AeroTheme.accentIndigo)
                            .accessibilityLabel("Search glossary terms")

                        if !searchText.isEmpty {
                            Button {
                                searchText = ""
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.body)
                                    .foregroundStyle(AeroTheme.textSecondary)
                            }
                            .accessibilityLabel("Clear search")
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .background(
                        Capsule()
                            .fill(AeroTheme.glass)
                            .overlay(
                                Capsule()
                                    .stroke(AeroTheme.glassBorder, lineWidth: 1)
                            )
                            .shadow(color: AeroTheme.shadowColor.opacity(0.1), radius: 8, x: 0, y: 4)
                    )
                    .padding(.horizontal, 24)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            Button {
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                                    selectedCategory = nil
                                }
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: "square.grid.2x2.fill")
                                        .font(.subheadline.weight(.bold))
                                        .accessibilityHidden(true)
                                    Text("All")
                                        .font(.subheadline.weight(.semibold))
                                }
                                .padding(.horizontal, 20)
                                .padding(.vertical, 12)
                                .foregroundStyle(selectedCategory == nil ? .white : AeroTheme.textSecondary)
                                .background(
                                    ZStack {
                                        if selectedCategory == nil {
                                            Capsule()
                                                .fill(AeroTheme.premiumGradient)
                                        } else {
                                            Capsule()
                                                .fill(AeroTheme.glass)
                                                .overlay(
                                                    Capsule()
                                                        .stroke(AeroTheme.glassBorder, lineWidth: 1)
                                                )
                                        }
                                    }
                                )
                            }
                            .accessibilityLabel("All categories")
                            .accessibilityAddTraits(selectedCategory == nil ? [.isSelected] : [])

                            ForEach(GlossaryCategory.allCases) { category in
                                Button {
                                    withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                                        selectedCategory = selectedCategory == category ? nil : category
                                    }
                                } label: {
                                    HStack(spacing: 8) {
                                        Image(systemName: icon(for: category))
                                            .font(.subheadline.weight(.bold))
                                            .accessibilityHidden(true)
                                        Text(chipLabel(for: category))
                                            .font(.subheadline.weight(.semibold))
                                    }
                                    .padding(.horizontal, 20)
                                    .padding(.vertical, 12)
                                    .foregroundStyle(selectedCategory == category ? .white : AeroTheme.textSecondary)
                                    .background(
                                        ZStack {
                                            if selectedCategory == category {
                                                Capsule()
                                                    .fill(AeroTheme.premiumGradient)
                                            } else {
                                                Capsule()
                                                    .fill(AeroTheme.glass)
                                                    .overlay(
                                                        Capsule()
                                                            .stroke(AeroTheme.glassBorder, lineWidth: 1)
                                                    )
                                            }
                                        }
                                    )
                                }
                                .accessibilityLabel(chipLabel(for: category))
                                .accessibilityAddTraits(selectedCategory == category ? [.isSelected] : [])
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.bottom, 10)
                    }
                    .accessibilityLabel("Filter by category")
                }
                .padding(.top, 0)
                .padding(.bottom, 10)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        let hasResults = filteredCategories.contains { category in
                            !filter(codes: allCodes, by: category, text: searchText).isEmpty
                        }

                        if !searchText.isEmpty && !hasResults {
                            VStack(spacing: 16) {
                                Spacer().frame(height: 40)
                                Image(systemName: "doc.text.magnifyingglass")
                                    .font(.largeTitle)
                                    .foregroundStyle(AeroTheme.textSecondary.opacity(0.4))
                                Text("No Results Found")
                                    .font(.title3.weight(.semibold))
                                    .foregroundStyle(AeroTheme.textPrimary)
                                Text("Try searching with a different\nterm or abbreviation.")
                                    .font(.subheadline)
                                    .foregroundStyle(AeroTheme.textSecondary)
                                    .multilineTextAlignment(.center)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.horizontal, 40)
                        } else {
                            ForEach(Array(filteredCategories.enumerated()), id: \.element.id) { index, category in
                                let codes = filter(codes: allCodes, by: category, text: searchText)
                                if !codes.isEmpty {
                                    categorySection(category: category, codes: codes, index: index)
                                }
                            }
                        }

                        Spacer(minLength: 100)
                    }
                    .padding(.horizontal, 20)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .navigationBar)
        .preferredColorScheme(.dark)
    }

    // MARK: Background

    private var backgroundLayer: some View {
        LinearGradient(
            colors: [
                AeroTheme.bgPage,
                AeroTheme.bgPageDeep
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }

    // Renders the section header and all GlossaryCards for a given category
    private func categorySection(category: GlossaryCategory, codes: [GlossaryEntry], index: Int) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(AeroTheme.skyBlue.opacity(0.15))
                        .frame(width: 32, height: 32)

                    Image(systemName: icon(for: category))
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(AeroTheme.skyBlue)
                }

                Text(category.rawValue)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(AeroTheme.textPrimary)

                Spacer()

                Text("\(codes.count)")
                    .font(.caption.weight(.semibold).monospacedDigit())
                    .foregroundStyle(AeroTheme.skyBlue)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill(AeroTheme.skyBlue.opacity(0.12))
                    )
            }
            .padding(.top, index == 0 ? 4 : 12)

            VStack(spacing: 10) {
                ForEach(codes) { code in
                    GlossaryCard(code: code)
                }
            }
        }
    }

    // Filters entries by category, then by search text matching short form, long form, or description
    private func filter(codes: [GlossaryEntry], by category: GlossaryCategory, text: String) -> [GlossaryEntry] {
        let codesInCat = codes.filter { $0.category == category }
        if text.isEmpty {
            return codesInCat
        }
        return codesInCat.filter { code in
            code.shortForm.localizedCaseInsensitiveContains(text) ||
            code.longForm.localizedCaseInsensitiveContains(text) ||
            code.description.localizedCaseInsensitiveContains(text)
        }
    }
}

#Preview {
    GlossaryView()
}
