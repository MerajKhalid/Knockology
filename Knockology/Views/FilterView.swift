// Views/FilterView.swift
import SwiftUI

struct FilterView: View {
    @Bindable var viewModel: MatchupListViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var optionsHeight = 0.0
    @State private var buttonHeight = 0.0
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Text("Sort and filter")
                        .condensedFont(size: 28, relativeTo: .title)
                        .accessibilityAddTraits(.isHeader)
                    Spacer()
                    Button("Reset", action: viewModel.resetFilters)
                        .frame(minWidth: 44, minHeight: 44)
                }
                
                ForEach(MatchupListViewModel.SortOption.allCases, id: \.self) { option in
                    SortOptionRow(option: option, selection: $viewModel.sortBy)
                }
                
                Stepper(minAtBatsText, value: $viewModel.minAtBats, in: 0...50)
                    .padding(.vertical, 14)
                
                LevelPicker(selected: viewModel.levels, toggle: viewModel.toggle)
            }
            .padding(.horizontal, AppStyle.margin)
            .padding(.top, 20)
            .onGeometryChange(for: Double.self) { $0.size.height } action: { optionsHeight = $0 }
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button("Show \(viewModel.filteredMatchups.count) of \(viewModel.matchups.count) matchups") {
                dismiss()
            }
            .buttonStyle(.primary)
            .padding(.horizontal, AppStyle.margin)
            .padding(.vertical, 16)
            .background(.appBackground)
            .onGeometryChange(for: Double.self) { $0.size.height } action: { buttonHeight = $0 }
        }
        .presentationDetents([.height(max(optionsHeight + buttonHeight, 200))])
        .presentationBackground(.appBackground)
    }
    
    private var minAtBatsText: String {
        switch viewModel.minAtBats {
        case 0: "Any number of at-bats"
        case 1: "At least 1 at-bat"
        case let count: "At least \(count) at-bats"
        }
    }
}

#Preview {
    let dataManager = DataManager(alwaysUseSampleData: true)
    dataManager.loadIfNeeded()
    return FilterView(viewModel: MatchupListViewModel(dataManager: dataManager))
}
