import ARKit
import RealityKit
import SwiftUI
import UIKit

@MainActor
class ObjectAnchorVisualization {
    
    private let textBaseHeight: Float = 0.08
    private let alpha: CGFloat = 1
    
    // NEW: random stats per object
    private let batteryPercent: Int
    private let powerUsage: Int
    
    var boundingBoxOutline: BoundingBoxOutline
    var entity: Entity

    init(for anchor: ObjectAnchor, withModel model: Entity? = nil) {
        
        // Generate randomized status values
        self.batteryPercent = Int.random(in: 45...100)
        self.powerUsage = Int.random(in: 5...30)
        
        boundingBoxOutline = BoundingBoxOutline(anchor: anchor, alpha: alpha)
        let entity = Entity()
        
        entity.transform = Transform(matrix: anchor.originFromAnchorTransform)
        entity.isEnabled = anchor.isTracked
        
        
        // --------------------------------------------------
        // NAME LABEL
        // --------------------------------------------------
        let nameFont = MeshResource.Font(name: "Helvetica", size: CGFloat(textBaseHeight * 0.6))!
        let nameMesh = MeshResource.generateText(
            anchor.referenceObject.name.replacingOccurrences(of: "_", with: " "),
            extrusionDepth: textBaseHeight * 0.03,
            font: nameFont
        )
        let nameMaterial = UnlitMaterial(color: .white)
        let nameText = ModelEntity(mesh: nameMesh, materials: [nameMaterial])

        nameText.position = [
            anchor.boundingBox.center.x - nameMesh.bounds.max.x / 2,
            anchor.boundingBox.extent.y + textBaseHeight * 0.7,   // higher spacing
            0
        ]
        entity.addChild(nameText)


        // --------------------------------------------------
        // BATTERY LABEL
        // --------------------------------------------------
        let batteryFont = MeshResource.Font(name: "Helvetica", size: CGFloat(textBaseHeight * 0.45))!
        let batteryMesh = MeshResource.generateText(
            "Battery: \(batteryPercent)%",
            extrusionDepth: textBaseHeight * 0.02,
            font: batteryFont
        )
        let batteryMaterial = UnlitMaterial(color: .yellow)
        let batteryText = ModelEntity(mesh: batteryMesh, materials: [batteryMaterial])

        batteryText.position = [
            anchor.boundingBox.center.x - batteryMesh.bounds.max.x / 2,
            anchor.boundingBox.extent.y + textBaseHeight * 0.35,  // below name
            0
        ]
        entity.addChild(batteryText)


        // --------------------------------------------------
        // POWER LABEL
        // --------------------------------------------------
        let powerFont = MeshResource.Font(name: "Helvetica", size: CGFloat(textBaseHeight * 0.45))!
        let powerMesh = MeshResource.generateText(
            "Power: \(powerUsage)W",
            extrusionDepth: textBaseHeight * 0.02,
            font: powerFont
        )
        let powerMaterial = UnlitMaterial(color: .yellow)
        let powerText = ModelEntity(mesh: powerMesh, materials: [powerMaterial])

        powerText.position = [
            anchor.boundingBox.center.x - powerMesh.bounds.max.x / 2,
            anchor.boundingBox.extent.y + textBaseHeight * 0.05,  // below battery
            0
        ]
        entity.addChild(powerText)

        
        
        // --------------------------------------------------
        // REMOVE OLD DUPLICATE STATUS TEXT (DELETED)
        // --------------------------------------------------
        // (This was causing the overlap — removed completely)
        // --------------------------------------------------
        
        
        entity.addChild(boundingBoxOutline.entity)
        
        self.entity = entity
        
        if let model {
            var wireFrameMaterial = PhysicallyBasedMaterial()
            wireFrameMaterial.triangleFillMode = .lines
            wireFrameMaterial.faceCulling = .back
            wireFrameMaterial.baseColor = .init(tint: .red)
            wireFrameMaterial.blending = .transparent(opacity: 0.4)
            
            self.applyMaterialRecursively(withModel: model, withMaterial: wireFrameMaterial)
            
            self.entity.addChild(model)
        }
    }
    
    private func applyMaterialRecursively(withModel model: Entity, withMaterial material: RealityFoundation.Material){
        if let modelEntity = model as? ModelEntity {
            modelEntity.model?.materials = [material]
        }
        for child in model.children {
            applyMaterialRecursively(withModel: child, withMaterial: material)
        }
    }
    
    func update(with anchor: ObjectAnchor) {
        entity.isEnabled = anchor.isTracked
        guard anchor.isTracked else { return }
        
        entity.transform = Transform(matrix: anchor.originFromAnchorTransform)
        boundingBoxOutline.update(with: anchor)
    }
    
    @MainActor
    class BoundingBoxOutline {
        private let thickness: Float = 0.004
        
        private var extent: SIMD3<Float> = [0, 0, 0]
        
        private var wires: [Entity] = []
        
        var entity: Entity

        fileprivate init(anchor: ObjectAnchor, color: UIColor = .red, alpha: CGFloat = 1.0) {
            let entity = Entity()
            
            let materials = [UnlitMaterial(color: color.withAlphaComponent(alpha))]
            let mesh = MeshResource.generateBox(size: [1.0, 1.0, 1.0])

            for _ in 0...11 {
                let wire = ModelEntity(mesh: mesh, materials: materials)
                wires.append(wire)
                entity.addChild(wire)
            }
            
            self.entity = entity
            
            update(with: anchor)
        }
        
        fileprivate func update(with anchor: ObjectAnchor) {
            entity.transform.translation = anchor.boundingBox.center
            
            // Update the outline only if the extent has changed.
            guard anchor.boundingBox.extent != extent else { return }
            extent = anchor.boundingBox.extent

            for index in 0...3 {
                wires[index].scale = SIMD3<Float>(extent.x, thickness, thickness)
                wires[index].position = [
                    0,
                    extent.y / 2 * (index % 2 == 0 ? -1 : 1),
                    extent.z / 2 * (index < 2 ? -1 : 1)
                ]
            }
            
            for index in 4...7 {
                wires[index].scale = SIMD3<Float>(thickness, extent.y, thickness)
                wires[index].position = [
                    extent.x / 2 * (index % 2 == 0 ? -1 : 1),
                    0,
                    extent.z / 2 * (index < 6 ? -1 : 1)
                ]
            }
            
            for index in 8...11 {
                wires[index].scale = SIMD3<Float>(thickness, thickness, extent.z)
                wires[index].position = [
                    extent.x / 2 * (index % 2 == 0 ? -1 : 1),
                    extent.y / 2 * (index < 10 ? -1 : 1),
                    0
                ]
            }
        }
    }
}
