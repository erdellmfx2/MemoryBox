import SwiftUI
import RealityKit
import RealityKitContent

struct ImmersiveView: View {
    @Bindable var viewModel: JournalViewModel
    
    var body: some View {
        RealityView { content, attachments in
            // Create a root entity
            let root = Entity()
            
            // Front Wall
            if let frontAttachment = attachments.entity(for: "FrontWall") {
                frontAttachment.position = [0, 1.5, -2]
                root.addChild(frontAttachment)
            }
            
            // Right Wall
            if let rightAttachment = attachments.entity(for: "RightWall") {
                rightAttachment.position = [2, 1.5, 0]
                // Text looks at user, so rotate -90 degrees around Y (or 90 depending on coord system, testing required)
                // RealityKit Y is up. Looking down -Z.
                // Left is -X, Right is +X.
                // Right wall needs to face -X to look at center.
                rightAttachment.orientation = simd_quatf(angle: .pi / -2, axis: [0, 1, 0])
                root.addChild(rightAttachment)
            }
            
            // Left Wall
            if let leftAttachment = attachments.entity(for: "LeftWall") {
                leftAttachment.position = [-2, 1.5, 0]
                // Needs to face +X
                leftAttachment.orientation = simd_quatf(angle: .pi / 2, axis: [0, 1, 0])
                root.addChild(leftAttachment)
            }
            
            // Ceiling
            if let ceilingAttachment = attachments.entity(for: "Ceiling") {
                ceilingAttachment.position = [0, 3, 0]
                // Rotate to face down? Or just flat.
                // Facing down means rotating -90 around X.
                ceilingAttachment.orientation = simd_quatf(angle: .pi / 2, axis: [1, 0, 0])
                root.addChild(ceilingAttachment)
            }
            
            content.add(root)
        } attachments: {
            Attachment(id: "FrontWall") {
                FrontWallView(viewModel: viewModel)
            }
            Attachment(id: "RightWall") {
                RightWallView()
            }
            Attachment(id: "LeftWall") {
                LeftWallView(viewModel: viewModel)
            }
            Attachment(id: "Ceiling") {
                CeilingView(viewModel: viewModel)
            }
        }
    }
}
