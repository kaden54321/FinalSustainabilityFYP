import SwiftUI

// MARK: - Tip Model
struct Tip: Identifiable, Codable {
    let id: UUID
    let text: String
    var isDone: Bool
    var isFavorite: Bool
    
    init(id: UUID = UUID(), text: String, isDone: Bool = false, isFavorite: Bool = false) {
        self.id = id
        self.text = text
        self.isDone = isDone
        self.isFavorite = isFavorite
    }
}

// MARK: - Challenge Model
struct Challenge: Identifiable, Codable {
    let id: UUID
    let text: String
    var isDone: Bool
    
    init(id: UUID = UUID(), text: String, isDone: Bool = false) {
        self.id = id
        self.text = text
        self.isDone = isDone
    }
}

// MARK: - Tip Card
struct TipCard: View {
    let title: String
    let color: Color
    let icon: String
    @Binding var tips: [Tip]
    @State private var showDetail = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .font(.largeTitle)
                    .foregroundColor(color)
                Text(title)
                    .font(.headline)
                    .foregroundColor(.white)
            }
            
            Button("Learn More") {
                showDetail = true
            }
            .buttonStyle(.borderedProminent)
            .tint(color)
            .fullScreenCover(isPresented: $showDetail) {
                TipDetailView(title: title, tips: $tips)
            }
        }
        .padding()
        .frame(width: 300)
        .background(.ultraThinMaterial)
        .cornerRadius(20)
        .shadow(radius: 10)
    }
}

// MARK: - Tip Detail Modal
struct TipDetailView: View {
    let title: String
    @Binding var tips: [Tip]
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        VStack(spacing: 20) {
            Text(title)
                .font(.largeTitle.bold())
                .padding(.top, 40)
            
            ScrollView {
                VStack(alignment: .leading, spacing: 15) {
                    ForEach($tips) { $tip in
                        HStack {
                            Text("• \(tip.text)")
                                .font(.title3)
                                .strikethrough(tip.isDone, color: .green)
                            Spacer()
                            Button { tip.isDone.toggle() } label: {
                                Image(systemName: tip.isDone ? "checkmark.circle.fill" : "circle")
                                    .foregroundColor(.green)
                            }
                            Button { tip.isFavorite.toggle() } label: {
                                Image(systemName: tip.isFavorite ? "star.fill" : "star")
                                    .foregroundColor(.yellow)
                            }
                        }
                    }
                }
                .padding()
            }
            
            Spacer()
            
            Button("Close") { dismiss() }
                .buttonStyle(.borderedProminent)
                .tint(.red)
                .padding(.bottom, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.ultraThinMaterial)
        .edgesIgnoringSafeArea(.all)
    }
}

// MARK: - Favorites Modal
struct FavoritesView: View {
    @Binding var categories: [(title: String, color: Color, icon: String, tips: [Tip])]
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Favorites")
                .font(.largeTitle.bold())
                .padding(.top, 40)
            
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    ForEach(categories.indices, id: \.self) { i in
                        let favTips = categories[i].tips.filter { $0.isFavorite }
                        if !favTips.isEmpty {
                            Text(categories[i].title)
                                .font(.title2.bold())
                                .padding(.bottom, 5)
                            ForEach(favTips) { tip in
                                HStack {
                                    Text("• \(tip.text)")
                                        .font(.title3)
                                    Spacer()
                                    Button {
                                        if let index = categories[i].tips.firstIndex(where: { $0.id == tip.id }) {
                                            categories[i].tips[index].isFavorite = false
                                        }
                                    } label: {
                                        Image(systemName: "star.slash")
                                            .foregroundColor(.red)
                                    }
                                }
                            }
                        }
                    }
                }
                .padding()
            }
            
            Spacer()
            
            Button("Close") { dismiss() }
                .buttonStyle(.borderedProminent)
                .tint(.red)
                .padding(.bottom, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.ultraThinMaterial)
        .edgesIgnoringSafeArea(.all)
    }
}

// MARK: - Daily Tip View
struct DailyTipView: View {
    @Binding var dailyTip: Tip?
    
    var body: some View {
        if let tip = dailyTip {
            VStack(spacing: 10) {
                Text("🌱 Daily Tip")
                    .font(.headline)
                
                HStack {
                    Text(tip.text)
                        .font(.subheadline)
                        .lineLimit(2)
                    Spacer()
                    Button { dailyTip?.isDone.toggle() } label: {
                        Image(systemName: dailyTip?.isDone == true ? "checkmark.circle.fill" : "circle")
                            .foregroundColor(.green)
                    }
                    Button { dailyTip?.isFavorite.toggle() } label: {
                        Image(systemName: dailyTip?.isFavorite == true ? "star.fill" : "star")
                            .foregroundColor(.yellow)
                    }
                }
                .padding()
                .background(.ultraThinMaterial)
                .cornerRadius(12)
            }
            .padding(.horizontal)
        }
    }
}

// MARK: - Challenge Card
struct ChallengeCard: View {
    @Binding var challenge: Challenge
    var onUpdate: () -> Void
    
    var body: some View {
        HStack {
            Text(challenge.text)
                .font(.subheadline)
                .lineLimit(2)
            Spacer()
            Button {
                challenge.isDone.toggle()
                onUpdate()
            } label: {
                Image(systemName: challenge.isDone ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(.green)
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(12)
    }
}

// MARK: - Virtual Plant View (5 stages)
struct VirtualPlantView: View {
    let progress: Double
    @State private var animatedProgress: Double = 0.0
    
    var body: some View {
        VStack {
            ZStack(alignment: .bottom) {
                Rectangle()
                    .fill(Color.brown)
                    .frame(width: 40, height: 150)
                
                Image(systemName: stageImage())
                    .resizable()
                    .scaledToFit()
                    .frame(width: 60, height: 50 + CGFloat(animatedProgress * 150))
                    .foregroundColor(.green)
                    .shadow(radius: 5)
                    .scaleEffect(1.0 + animatedProgress * 0.5, anchor: .bottom)
                    .animation(.easeOut(duration: 1.0), value: animatedProgress)
            }
            
            if progress >= 1.0 {
                Text("🎉 Congrats! The tree has grown fully today!")
                    .font(.headline)
                    .foregroundColor(.green)
                    .padding(.top, 10)
            }
        }
        .onAppear { animatedProgress = progress }
        .onChange(of: progress) { newValue in
            withAnimation { animatedProgress = newValue }
        }
    }
    
    func stageImage() -> String {
        switch progress {
        case 0..<0.2: return "seedling"
        case 0.2..<0.4: return "leaf.fill"
        case 0.4..<0.6: return "leaf.arrow.circlepath"
        case 0.6..<0.8: return "tree.fill"
        default: return "tree.fill"
        }
    }
}

// MARK: - Game Models
enum GameItemType { case recyclable, nonRecyclable }

struct GameFallingItem: Identifiable {
    let id = UUID()
    let type: GameItemType
    let label: String
    var xPosition: CGFloat
    var yPosition: CGFloat = -50
}

let recyclableObjects = ["Paper", "Plastic Bottle", "Tin Can", "Cardboard", "Glass Jar"]
let nonRecyclableObjects = ["Pizza Box", "Food Waste", "Styrofoam", "Plastic Bag", "Ceramic Cup"]

// MARK: - Game View
struct GameView: View {
    @Binding var growthProgress: Double
    @Environment(\.dismiss) var dismiss

    @State private var playerPosition: CGFloat = 0
    @State private var items: [GameFallingItem] = []
    @State private var score: Int = 0
    @State private var caughtItems: Int = 0
    @State private var totalItems: Int = 0
    @State private var timeRemaining: Int = 30
    @State private var gameOver = false

    let timer = Timer.publish(every: 0.02, on: .main, in: .common).autoconnect()
    let spawnTimer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.blue.opacity(0.2).ignoresSafeArea()

                VStack {
                    HStack {
                        VStack(alignment: .leading) {
                            Text("Score: \(score)")
                                .font(.title)
                                .bold()
                                .foregroundColor(.white)
                            Text("Time: \(timeRemaining)s")
                                .font(.title2.bold())
                                .foregroundColor(.white)
                        }

                        Spacer()

                        // ✅ Exit button
                        Button(action: { dismiss() }) {
                            Label("Exit", systemImage: "xmark.circle.fill")
                                .font(.title2)
                                .foregroundColor(.red)
                        }
                        .padding(.trailing)
                    }
                    .padding()
                    Spacer()
                }

                // Paddle
                Rectangle()
                    .fill(Color.green)
                    .frame(width: 100, height: 20)
                    .position(x: playerPosition == 0 ? geometry.size.width / 2 : playerPosition,
                              y: geometry.size.height - 50)
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                playerPosition = min(max(50, value.location.x), geometry.size.width - 50)
                            }
                    )

                // Falling items
                ForEach(items) { item in
                    Text(item.label)
                        .font(.system(size: 32, weight: .bold)) // made text slightly bigger
                        .foregroundColor(.green) // both same color for difficulty
                        .position(x: item.xPosition, y: item.yPosition)
                }

                // Game Over screen
                if gameOver {
                    VStack(spacing: 20) {
                        Text("⏱ Game Over!")
                            .font(.largeTitle.bold())
                            .foregroundColor(.white)

                        Text("Final Score: \(score)")
                            .font(.title)
                            .foregroundColor(.white)

                        let accuracy = totalItems > 0 ? Int(Double(caughtItems) / Double(totalItems) * 100) : 0
                        Text("Accuracy: \(accuracy)%")
                            .font(.title2)
                            .foregroundColor(.white)

                        Button("Close") { dismiss() }
                            .buttonStyle(.borderedProminent)
                            .tint(.orange)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.black.opacity(0.7))
                    .cornerRadius(20)
                }
            }
            .onReceive(timer) { _ in if !gameOver { updateItems(viewHeight: geometry.size.height) } }
            .onReceive(spawnTimer) { _ in if !gameOver { spawnItem(viewWidth: geometry.size.width) } }
            .onAppear { startTimer() }
        }
    }

    // MARK: - Functions

    func spawnItem(viewWidth: CGFloat) {
        let isRecyclable = Bool.random()
        let type: GameItemType = isRecyclable ? .recyclable : .nonRecyclable
        let label = isRecyclable ? recyclableObjects.randomElement()! : nonRecyclableObjects.randomElement()!
        let x = CGFloat.random(in: 50...(viewWidth - 50))
        items.append(GameFallingItem(type: type, label: label, xPosition: x))
        totalItems += 1
    }

    func updateItems(viewHeight: CGFloat) {
        for i in items.indices.reversed() {
            items[i].yPosition += 3
            if abs(items[i].yPosition - (viewHeight - 50)) < 20 &&
                abs(items[i].xPosition - playerPosition) < 50 {
                if items[i].type == .recyclable {
                    score += 1
                    caughtItems += 1
                } else {
                    score = max(0, score - 1)
                }
                items.remove(at: i)
                updateGrowth()
                continue
            }
            if items[i].yPosition > viewHeight + 50 { items.remove(at: i) }
        }
    }

    func updateGrowth() {
        growthProgress = min(1.0, growthProgress + 0.01)
    }

    func startTimer() {
        Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { t in
            if timeRemaining > 0 {
                timeRemaining -= 1
            } else {
                gameOver = true
                t.invalidate()
            }
        }
    }
}

// MARK: - Local Device Model
struct Device: Identifiable {
    let id = UUID()
    let name: String
    let type: DeviceType
    let powerUsage: Double
    let lumenLevel: Int?
    
    enum DeviceType {
        case light, plug, other
    }
}

// MARK: - Energy Dashboard Navigation
struct EnergyDashboardButton: View {
    @State private var showDashboard = false
    
    var body: some View {
        Button {
            showDashboard = true
        } label: {
            HStack {
                Image(systemName: "bolt.fill")
                Text("Energy Dashboard")
            }
            .font(.headline)
            .padding()
            .foregroundColor(.white)
            .background(.green)
            .cornerRadius(12)
        }
        .fullScreenCover(isPresented: $showDashboard) {
            EnergyDashboardView() // Use your EnergyDashboardView here
        }
    }
}


// MARK: - ToDoItem Model
struct ToDoItem: Identifiable {
    let id = UUID()
    let title: String
    var isChecked: Bool
}

// MARK: - Main ContentView
struct ContentView: View {
    @StateObject var aqaraCloudService = AqaraCloudService()
    @State private var selectedCloudDevice: AqaraCloudService.AqaraDevice? = nil
    @State private var showCloudDashboard = false
    @State private var showToDoSheet = false
    @State private var toDoItems: [ToDoItem] = [
        ToDoItem(title: "Turn off unused lights", isChecked: false),
        ToDoItem(title: "Unplug chargers", isChecked: false),
        ToDoItem(title: "Check TV standby mode", isChecked: false)
    ]
    @State private var devices: [Device] = [
        Device(name: "Living Room Light", type: .light, powerUsage: 12.5, lumenLevel: 800)
    ]
    @State private var showFavorites = false
    @State private var showGame = false
    @State private var dailyTip: Tip?
    
    @AppStorage("savedGrowthProgress") private var savedProgress: Double = 0.0
    
    @State private var categories: [(title: String, color: Color, icon: String, tips: [Tip])] = [
        ("Energy Saving", .green, "lightbulb.fill", [
            Tip(text: "Use LED bulbs instead of incandescent ones"),
                    Tip(text: "Turn off unused lights and fans"),
                    Tip(text: "Use smart plugs for appliances"),
                    Tip(text: "Unplug chargers when not in use"),
                    Tip(text: "Air dry clothes instead of using a dryer"),
                    Tip(text: "Set your air conditioner to 25°C"),
                    Tip(text: "Use energy-efficient appliances"),
                    Tip(text: "Use natural lighting during the day"),
                    Tip(text: "Turn off your computer instead of leaving it on standby"),
                    Tip(text: "Defrost your fridge regularly to improve efficiency")
        ]),
        ("Recycle", .blue, "recycle", [
            Tip(text: "Sort your waste properly"),
                    Tip(text: "Reuse containers and packaging"),
                    Tip(text: "Compost organic waste"),
                    Tip(text: "Avoid single-use plastics"),
                    Tip(text: "Donate old clothes or items instead of throwing them away"),
                    Tip(text: "Use refillable products (e.g., detergents, shampoo)"),
                    Tip(text: "Recycle old electronics responsibly"),
                    Tip(text: "Bring your own shopping bag"),
                    Tip(text: "Upcycle glass jars into storage containers"),
                    Tip(text: "Learn what materials are recyclable in your area")
        ]),
        ("Water Conservation", .teal, "drop.fill", [
            Tip(text: "Turn off taps when not in use"),
                    Tip(text: "Fix leaking taps and pipes immediately"),
                    Tip(text: "Collect rainwater for plants"),
                    Tip(text: "Use a bucket instead of a hose to wash your car"),
                    Tip(text: "Take shorter showers"),
                    Tip(text: "Use water-efficient faucets and showerheads"),
                    Tip(text: "Only run the washing machine with a full load"),
                    Tip(text: "Water plants in the early morning or late evening"),
                    Tip(text: "Reuse water from washing fruits or vegetables for plants"),
                    Tip(text: "Avoid overwatering your garden")
        ])
    ]
    
    @State private var challenges: [Challenge] = [
        Challenge(text: "Turn off unused electronics"),
        Challenge(text: "Recycle one plastic item"),
        Challenge(text: "Save water by shorter showers"),
        Challenge(text: "Use reusable bag for shopping"),
        Challenge(text: "Switch off lights when leaving room")
    ]
    
    private var growthProgress: Double {
        let completed = challenges.filter { $0.isDone }.count
        let progress = Double(completed)/5.0
        DispatchQueue.main.async { savedProgress = progress }
        return progress
    }
    
    private func resetDailyItems() {
        for i in challenges.indices { challenges[i].isDone = false }
        let allTips = categories.flatMap { $0.tips }
        dailyTip = allTips.randomElement()
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Dashboard summary at the top
                DashboardSummaryView(
                    devices: devices,
                    aqaraDevices: aqaraCloudService.devices
                )
                
                DailyTipView(dailyTip: $dailyTip)
                
                VirtualPlantView(progress: growthProgress)
                    .padding(.vertical, 20)
                
                VStack(alignment: .leading, spacing: 10) {
                    Text("🌟 Daily Challenges")
                        .font(.headline)
                        .padding(.horizontal)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach($challenges) { $challenge in
                                ChallengeCard(challenge: $challenge) { _ = growthProgress }
                                    .frame(width: 250)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                
                // MARK: - Energy Dashboard Button
                HStack {
                    EnergyDashboardButton()
                    Spacer()
                }
                .padding(.horizontal)
                
                HStack {
                    Text("🌱 Sustainable Game")
                        .font(.largeTitle.bold())
                    Spacer()
                    Button {
                        showGame = true
                    } label: {
                        Image(systemName: "gamecontroller.fill")
                            .font(.title)
                            .foregroundColor(.orange)
                    }
                    .fullScreenCover(isPresented: $showGame) { GameView(growthProgress: $savedProgress) }
                }
                .padding(.horizontal)
                
                HStack {
                    Text("Sustainability Tips")
                        .font(.largeTitle.bold())
                        .padding(.top, 10)
                    Spacer()
                    Button {
                        showFavorites = true
                    } label: {
                        Image(systemName: "star.fill")
                            .font(.title)
                            .foregroundColor(.yellow)
                    }
                    .fullScreenCover(isPresented: $showFavorites) { FavoritesView(categories: $categories) }
                }
                .padding(.horizontal)
                
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 20) {
                        ForEach(categories.indices, id: \.self) { i in
                            TipCard(title: categories[i].title,
                                    color: categories[i].color,
                                    icon: categories[i].icon,
                                    tips: $categories[i].tips)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 40)
                }
            }
            .padding(.top, 20)
        }
        .onAppear { resetDailyItems() }
    }
}

#Preview {
    ContentView()
}
