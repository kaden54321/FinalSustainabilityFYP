import SwiftUI

struct Appliance: Identifiable {
    let id = UUID()
    let name: String
    var isOn: Bool
    var powerUsage: Double // in watts
}

struct EnergyDashboardView: View {
    @Environment(\.dismiss) var dismiss   // Allows going back to the previous page
    
    @State private var appliances: [Appliance] = [
        Appliance(name: "Lamp", isOn: true, powerUsage: 60),
        Appliance(name: "Air Conditioner", isOn: true, powerUsage: 1200),
        Appliance(name: "TV", isOn: false, powerUsage: 150),
        Appliance(name: "Washing Machine", isOn: false, powerUsage: 500),
        Appliance(name: "Laptop", isOn: true, powerUsage: 100)
    ]
    
    var totalPowerUsage: Double {
        appliances.filter { $0.isOn }.map { $0.powerUsage }.reduce(0, +)
    }
    
    var body: some View {
        VStack(spacing: 20) {
            
            // Back Button
            HStack {
                Button(action: {
                    dismiss()   // Go back to previous screen
                }) {
                    Label("Back to Home", systemImage: "arrow.left.circle.fill")
                        .font(.headline)
                        .foregroundColor(.blue)
                }
                .padding(.leading)
                
                Spacer()
            }
            .padding(.top)
            
            Text("🏠 Energy Dashboard")
                .font(.largeTitle)
                .bold()
                .padding(.top, 10)
            
            Text("Total Power Usage: \(Int(totalPowerUsage)) W")
                .font(.title2)
                .foregroundColor(totalPowerUsage > 1000 ? .red : .green)
                .padding(.bottom, 10)
            
            ProgressView(value: totalPowerUsage, total: 2000)
                .tint(totalPowerUsage > 1000 ? .red : .green)
                .padding(.horizontal)
            
            ScrollView {
                ForEach($appliances) { $appliance in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(appliance.name)
                                .font(.headline)
                            Text(appliance.isOn ? "\(Int(appliance.powerUsage)) W" : "0 W")
                                .foregroundColor(.gray)
                        }
                        Spacer()
                        Toggle(isOn: $appliance.isOn) {
                            Text(appliance.isOn ? "On" : "Off")
                                .foregroundColor(appliance.isOn ? .green : .red)
                        }
                        .toggleStyle(SwitchToggleStyle(tint: .green))
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    .padding(.horizontal)
                }
            }
            
            if totalPowerUsage > 1000 {
                Text("⚡ Tip: Try turning off unused appliances to save energy!")
                    .font(.body)
                    .foregroundColor(.orange)
                    .padding()
                    .multilineTextAlignment(.center)
            }
            
            Spacer()
        }
        .padding()
    }
}

#Preview {
    EnergyDashboardView()
}
