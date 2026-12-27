import SwiftUI

/// Notices above matchups: sample data, or a refresh that failed while older matchups stay on screen.
struct MatchupNotices: View {
    let viewModel: MatchupListViewModel
    
    var body: some View {
        VStack(spacing: 0) {
            if viewModel.isShowingSampleData {
                SampleDataBanner()
            }
            
            if viewModel.error != nil, !viewModel.matchups.isEmpty {
                RefreshFailedNotice(lastUpdated: viewModel.lastUpdated)
            }
        }
        .padding(.horizontal, AppStyle.margin)
    }
}
