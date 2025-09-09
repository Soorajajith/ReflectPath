import SwiftUI
import AVFoundation

// MARK: - Data Model for a Goal
struct Goal: Identifiable, Codable {
    var id: UUID = UUID() // default value that can be overwritten when decoding
    var text: String
    var progress: Int
}

// MARK: - Observable Object to Store Goals
class GoalsStore: ObservableObject {
    @Published var goals: [Goal] = []
}

// MARK: - Main Content View with Tab Navigation
struct ContentView: View {
    @StateObject private var goalsStore = GoalsStore()
    
    var body: some View {
        TabView {
            NavigationView {
                ReflectionView()
            }
            .tabItem {
                Label("Reflect", systemImage: "moon.stars")
            }
            
            NavigationView {
                JournalView()
            }
            .tabItem {
                Label("Journal", systemImage: "book")
            }
            
            NavigationView {
                GoalsView()
                    .environmentObject(goalsStore)
            }
            .tabItem {
                Label("Goals", systemImage: "target")
            }
        }
    }
}

// MARK: - Reflection View with Timer, Speech, and Navigation Button
struct ReflectionView: View {
    @State private var timeRemaining = 300 // 5 minutes
    @State private var isRunning = false
    @State private var timer: Timer? = nil
    @State private var showGoalLink = false
    let speechSynthesizer = AVSpeechSynthesizer()
    
    var body: some View {
        VStack(spacing: 30) {
            Text("Reflection Timer")
                .font(.title)
                .padding(.top)
            
            Text(timeString(time: timeRemaining))
                .font(.system(size: 60, weight: .bold, design: .monospaced))
            
            HStack(spacing: 40) {
                Button(action: startTimer) {
                    Text("Start")
                        .padding()
                        .frame(minWidth: 100)
                        .background(Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                
                Button(action: {
                    stopTimer()
                }) {
                    Text("Stop")
                        .padding()
                        .frame(minWidth: 100)
                        .background(Color.red)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
            }
            
            // Show a navigation button when the timer stops or finishes.
            if showGoalLink {
                NavigationLink(destination: GoalsView().environmentObject(GoalsStore())) {
                    Text("Write Today's Goal")
                        .padding()
                        .frame(minWidth: 200)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                .padding(.top, 20)
            }
            
            Spacer()
        }
        .padding()
    }
    
    func startTimer() {
        // Reset state for a new session.
        timeRemaining = 300
        showGoalLink = false
        speakInstruction()
        
        isRunning = true
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if timeRemaining > 0 {
                timeRemaining -= 1
            } else {
                stopTimer()
            }
        }
    }
    
    func stopTimer() {
        isRunning = false
        timer?.invalidate()
        showGoalLink = true
    }
    
    func timeString(time: Int) -> String {
        let minutes = time / 60
        let seconds = time % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    func speakInstruction() {
        let utterance = AVSpeechUtterance(string: "Please close your eyes and imagine your whole day today.")
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        speechSynthesizer.speak(utterance)
    }
}

// MARK: - Journal View for Writing Reflections
struct JournalView: View {
    @State private var journalText = ""
    
    var body: some View {
        VStack {
            Text("Journal Entry")
                .font(.title)
                .padding()
            
            TextEditor(text: $journalText)
                .frame(height: 300)
                .overlay(RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.gray.opacity(0.5), lineWidth: 1))
                .padding()
            
            Button(action: saveJournal) {
                Text("Save")
                    .padding()
                    .frame(minWidth: 150)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            Spacer()
        }
        .padding()
    }
    
    func saveJournal() {
        print("Journal Saved: \(journalText)")
    }
}

// MARK: - Goals View for Setting and Tracking Goals
struct GoalsView: View {
    @EnvironmentObject var goalsStore: GoalsStore
    @State private var goalText = ""
    @State private var progress = 0.0
    
    var body: some View {
        VStack {
            Text("Set a Goal")
                .font(.title)
                .padding()
            
            TextField("Enter your goal", text: $goalText)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding()
            
            Slider(value: $progress, in: 0...100, step: 5)
                .padding()
            
            Text("Progress: \(Int(progress))%")
                .padding()
            
            Button(action: saveGoal) {
                Text("Save Goal")
                    .padding()
                    .frame(minWidth: 150)
                    .background(Color.orange)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            .padding(.bottom)
            
            // List of saved goals.
            if !goalsStore.goals.isEmpty {
                List(goalsStore.goals) { goal in
                    VStack(alignment: .leading) {
                        Text(goal.text)
                            .font(.headline)
                        Text("Progress: \(goal.progress)%")
                            .font(.subheadline)
                    }
                }
            }
            
            Spacer()
        }
        .padding()
    }
    
    func saveGoal() {
        let newGoal = Goal(text: goalText, progress: Int(progress))
        goalsStore.goals.append(newGoal)
        // Clear inputs after saving
        goalText = ""
        progress = 0.0
        print("Goal Saved: \(newGoal.text) - Progress: \(newGoal.progress)%")
    }
}

// MARK: - Main App Entry Point
@main
struct ReflectivePathApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
