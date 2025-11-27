import Foundation
import SwiftUI

class AqaraCloudService: ObservableObject {
    // Replace with your actual credentials
    private let appId = "1433425246157422592c1d10"
    private let appKey = "z8l06w87lzre7zec3g8n3cqzorcab3eu"
    private let accessToken = "0515c1b718a5597372999da7abde6a20"
    private let baseURL = "https://open-sg.aqara.com/v3.0/open/api"

    @Published var devices: [AqaraDevice] = []
    @Published var errorMessage: String? = nil

    struct AqaraDevice: Identifiable {
        let id: String
        let name: String
        let model: String
        let status: [String: Any]
    }

    func fetchDevices() {
        guard let url = URL(string: baseURL) else { return }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        // Example request body for device list (refer to Aqara API docs for details)
        let body: [String: Any] = [
            "app_id": appId,
            "key": appKey,
            "method": "device.list",
            "timestamp": Int(Date().timeIntervalSince1970)
        ]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)

        URLSession.shared.dataTask(with: request) { data, response, error in
            guard let data = data, error == nil else {
                DispatchQueue.main.async { self.errorMessage = error?.localizedDescription }
                return
            }
            do {
                if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let result = json["result"] as? [String: Any],
                   let deviceList = result["list"] as? [[String: Any]] {
                    let devices = deviceList.compactMap { dict -> AqaraDevice? in
                        guard let id = dict["device_id"] as? String,
                              let name = dict["device_name"] as? String,
                              let model = dict["model"] as? String else { return nil }
                        return AqaraDevice(id: id, name: name, model: model, status: dict)
                    }
                    DispatchQueue.main.async { self.devices = devices }
                } else {
                    DispatchQueue.main.async { self.errorMessage = "Invalid response format" }
                }
            } catch {
                DispatchQueue.main.async { self.errorMessage = error.localizedDescription }
            }
        }.resume()
    }

    func fetchDeviceStatus(deviceId: String, completion: @escaping ([String: Any]?) -> Void) {
        guard let url = URL(string: baseURL) else { completion(nil); return }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        // Example request body for device status (refer to Aqara API docs for details)
        let body: [String: Any] = [
            "app_id": appId,
            "key": appKey,
            "method": "device.status",
            "device_id": deviceId,
            "timestamp": Int(Date().timeIntervalSince1970)
        ]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)

        URLSession.shared.dataTask(with: request) { data, response, error in
            guard let data = data, error == nil else { completion(nil); return }
            do {
                if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let result = json["result"] as? [String: Any] {
                    completion(result)
                } else {
                    completion(nil)
                }
            } catch {
                completion(nil)
            }
        }.resume()
    }
}
