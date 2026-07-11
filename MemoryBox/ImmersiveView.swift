import SwiftUI
import RealityKit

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
            
            // Sky Portal (formerly Ceiling)
            if let ceilingAttachment = attachments.entity(for: "Ceiling") {
                // Positioned slightly to the right (1.2m) and forward (-0.5m)
                ceilingAttachment.position = [1.2, 1.2, -1.0]
                // Face the user (no rotation needed for vertical standing plate)
                ceilingAttachment.orientation = simd_quatf(angle: 0, axis: [1,0,0])
                ceilingAttachment.scale = [1.5, 1.5, 1.5]
                root.addChild(ceilingAttachment)
            }
            
            content.add(root)
        } attachments: {
            Attachment(id: "FrontWall") {
                FrontWallView(viewModel: viewModel)
            }
            Attachment(id: "RightWall") {
                JournalComposerPanel(viewModel: viewModel)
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
