// APITestView.swift - Fixed optional unwrapping
import SwiftUI
import Combine

struct APITestView: View {
    @State private var testResults: [String] = []
    @State private var isLoading = false
    
    var body: some View {
        VStack {
            Button("Test API Calls") {
                testAPICalls()
            }
            .disabled(isLoading)
            
            if isLoading {
                ProgressView()
            }
            
            ScrollView {
                LazyVStack(alignment: .leading) {
                    ForEach(testResults, id: \.self) { result in
                        Text(result)
                            .font(.caption)
                            .padding(4)
                    }
                }
            }
        }
        .padding()
    }
    
    private func testAPICalls() {
        isLoading = true
        testResults = []
        
        let api = MLBStatsAPI.shared
        
        // Test 1: Today's schedule
        addResult("Testing today's schedule...")
        
        let cancellable = api.fetchTodaysGames()
            .sink(
                receiveCompletion: { completion in
                    self.isLoading = false
                    switch completion {
                    case .failure(let error):
                        self.addResult("❌ Schedule API Error: \(error)")
                    case .finished:
                        self.addResult("✅ Schedule API completed")
                    }
                },
                receiveValue: { response in
                    self.addResult("✅ Schedule received: \(response.dates.count) dates")
                    if let games = response.dates.first?.games {
                        self.addResult("📊 Games today: \(games.count)")
                        for game in games.prefix(3) {
                            self.addResult("🏟️ \(game.teams.away.team.name) @ \(game.teams.home.team.name)")
                            self.addResult("   Status: \(game.status.statusCode)")
                            if let awayPitcher = game.teams.away.probablePitcher {
                                self.addResult("   Away pitcher: \(awayPitcher.fullName) (ID: \(awayPitcher.id))")
                                
                                // Test individual player API call
                                self.testPlayerAPI(playerId: awayPitcher.id, playerName: awayPitcher.fullName)
                            }
                        }
                    }
                }
            )
    }
    
    private func testPlayerAPI(playerId: Int, playerName: String) {
        addResult("Testing player API for \(playerName) (ID: \(playerId))...")
        
        let api = MLBStatsAPI.shared
        let cancellable = api.fetchPitcherStats(pitcherId: playerId)
            .sink(
                receiveCompletion: { completion in
                    switch completion {
                    case .failure(let error):
                        self.addResult("❌ Player API Error for \(playerId): \(error)")
                    case .finished:
                        break
                    }
                },
                receiveValue: { response in
                    self.addResult("✅ Player data received for \(playerId)")
                    if let person = response.people?.first {
                        self.addResult("   Name: \(person.fullName)")
                        self.addResult("   Team: \(person.currentTeam?.name ?? "No team")")
                    }
                    
                    // FIXED: Properly unwrap optional stats array
                    if let stats = response.people?.first?.stats?.first?.splits.first?.stat {
                        self.addResult("   ERA: \(stats.era)")
                        self.addResult("   Wins: \(stats.wins)")
                    } else {
                        self.addResult("   ⚠️ No stats found")
                    }
                }
            )
    }
    
    private func addResult(_ text: String) {
        DispatchQueue.main.async {
            self.testResults.append(text)
        }
    }
}
