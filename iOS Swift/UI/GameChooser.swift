//
//  GameChooser.swift
//  iOS Swift
//
//  Created by Ivica Petrsoric on 02.11.2026..
//  Copyright © 2026 ivica petrsoric. All rights reserved.
//

import SwiftUI

struct GameChooser: View {
    
    // MARK: Data owned by me
    @State private var selection: CodeBreaker? = nil
    @State private var sortOption: GameList.SortOption = .name
    @State private var search: String = ""
        
    var body: some View {
        NavigationSplitView(columnVisibility: .constant(.all)) {
            Picker("Sort By", selection: $sortOption.animation(.default)) {
                ForEach(GameList.SortOption.allCases, id: \.self) { option in
                    Text(option.title)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)
            
            GameList(sortBy: sortOption, nameContains: search, selection: $selection)
                .navigationTitle("CodeBreaker")
                .searchable(text: $search,
                            placement: .navigationBarDrawer(displayMode: .always))

        }  detail: {
            if let selection = selection {
                CodeBreakerView(game: selection)
                    .navigationTitle(selection.name)
                    .navigationBarTitleDisplayMode(.inline)
            } else {
                Text("Choose a game")
            }
        }
        .navigationSplitViewStyle(.balanced)

    }
}

#Preview {
    GameChooser()
}
