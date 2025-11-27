import SwiftUICore


// Swift
struct DashboardSummaryView: View {
    let devices: [Device]
    let aqaraDevices: [AqaraCloudService.AqaraDevice]

    var totalPowerUsage: Double {
        devices.reduce(0) { $0 + $1.powerUsage }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Dashboard Summary")
                .font(.title2)
                .fontWeight(.bold)
            HStack {
                VStack(alignment: .leading) {
                    Text("Local Devices: \(devices.count)")
                    Text("Aqara Devices: \(aqaraDevices.count)")
                }
                Spacer()
                VStack(alignment: .trailing) {
                    Text("Total Power Usage")
                    Text("\(totalPowerUsage, specifier: "%.1f") W")
                        .font(.headline)
                        .foregroundColor(.green)
                }
            }
        }
        .padding()
        .background(
            LinearGradient(
                gradient: Gradient(colors: [Color.accentColor.opacity(0.3), Color.green.opacity(0.2)]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(16)
        .shadow(radius: 8)
    }
}
