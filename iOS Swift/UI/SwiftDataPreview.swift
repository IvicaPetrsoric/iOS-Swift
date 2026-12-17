//
//  SwiftDataPreview.swift
//  iOS Swift
//
//  Created by Ivica Petrsoric on 15.12.2026..
//  Copyright © 2026 ivica petrsoric. All rights reserved.
//

import SwiftUI
import SwiftData

struct SwiftDataPreview: PreviewModifier {
    
    static func makeSharedContext() async throws -> ModelContainer {
        let container = try ModelContainer(
            for: CodeBreaker.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        
        // maybe load up ome sample data into container.mainContext
        
        return container
    }
    
    func body(content: Content, context: ModelContainer) -> some View {
        content.modelContainer(context)
    }
}

extension PreviewTrait<Preview.ViewTraits> {
    @MainActor static var swiftData: Self = .modifier(SwiftDataPreview())
}
