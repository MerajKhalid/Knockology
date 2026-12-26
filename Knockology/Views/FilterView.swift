// Views/FilterView.swift
import SwiftUI

struct FilterView: View {
    @ObservedObject var viewModel: MatchupListViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Minimum At-Bats")) {
                    Stepper("Min AB: \(viewModel.minAtBats)", value: $viewModel.minAtBats, in: 0...50, step: 1)
                }
                
                Section(header: Text("Favorability Filter")) {
                    Picker("Favorability", selection: $viewModel.selectedFavorability) {
                        Text("All").tag(MatchupScore.Favorability?.none)
                        ForEach(MatchupScore.Favorability.allCases, id: \.self) { favorability in
                            Text(favorability.rawValue).tag(favorability as MatchupScore.Favorability?)
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                }
                
                Section(header: Text("Sort By")) {
                    Picker("Sort By", selection: $viewModel.sortBy) {
                        ForEach(MatchupListViewModel.SortOption.allCases, id: \.self) { option in
                            Text(option.rawValue).tag(option)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }
                
                Section {
                    HStack {
                        Text("Filtered Results:")
                        Spacer()
                        Text("\(viewModel.filteredMatchups.count)")
                            .fontWeight(.semibold)
                    }
                }
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Reset") {
                        viewModel.minAtBats = AppConstants.minimumAtBatsDefault
                        viewModel.selectedFavorability = nil
                        viewModel.sortBy = .score
                    }
                }
            }
        }
    }
}
