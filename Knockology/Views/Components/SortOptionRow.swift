// Views/Components/SortOptionRow.swift
import SwiftUI

struct SortOptionRow: View {
    let option: MatchupListViewModel.SortOption
    @Binding var selection: MatchupListViewModel.SortOption
    
    var body: some View {
        let isSelected = selection == option
        
        Button {
            selection = option
        } label: {
            VStack(spacing: 0) {
                HStack {
                    Text(option.rawValue)
                        .fontWeight(isSelected ? .bold : .regular)
                    Spacer()
                    if isSelected {
                        Image(systemName: "checkmark")
                            .bold()
                            .foregroundStyle(.tint)
                            .accessibilityHidden(true)
                    }
                }
                .frame(minHeight: 44)
                Hairline()
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
