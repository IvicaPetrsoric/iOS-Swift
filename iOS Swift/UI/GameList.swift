//
//  GameList.swift
//  iOS Swift
//
//  Created by Ivica Petrsoric on 05.11.2026..
//  Copyright © 2026 ivica petrsoric. All rights reserved.
//

import SwiftUI
import SwiftData

struct GameList: View {
    
    @Environment(\.modelContext) var modelContext
    
    @Binding var selection: CodeBreaker?
//    @Query(sort: \CodeBreaker.name, order: .forward) private var games: [CodeBreaker]
    @Query private var games: [CodeBreaker]

    
    @State private var gameToEdit: CodeBreaker?
    
    init(
        sortBy: SortOption,
        nameContains search: String = "",
        selection: Binding<CodeBreaker?>
    ) {
        _selection = selection
        
        let lowercaseSearch = search.lowercased()
        let capitalizedSearch = lowercaseSearch.capitalized
        
        let predicate = #Predicate<CodeBreaker> { game in
            search.isEmpty || game.name.contains(lowercaseSearch) || game.name.contains(capitalizedSearch)
        }
        
        switch sortBy {
        case .name:
            _games = Query(filter: predicate, sort: \CodeBreaker.name)
        case .recent:
            _games = Query(filter: predicate, sort: \CodeBreaker.lastAttemptDate, order: .reverse)
        }
    }
    
    enum SortOption: CaseIterable {
        case name
        case recent
        
        var title: String {
            switch self {
            case .name: return "Sort by Name"
            case .recent: return "Recent"
            }
        }
    }

    var body: some View {
        List(selection: $selection) {
            ForEach(games) { game in
                NavigationLink(value: game) {
                    GameSummary(game: game)
                }
                .contextMenu {
                    editButton(for: game) // editing a game
                    deleteButton(for: game)
                }
                .swipeActions(edge: .leading) {
                    editButton(for: game).tint(.accentColor)
                }
            }
            .onDelete { offsets in
                for offset in offsets {
                    modelContext.delete(games[offset])
                }
            }
//            .onMove { offset, destination in
//                games.move(fromOffsets: offset, toOffset: destination)
//            }
        }
        .onChange(of: games) { _ in
            if let selection, !games.contains(selection) {
                self.selection = nil
            }
        }
        .listStyle(.plain)
        .toolbar {
            addButton
            EditButton() // editing the lift of games
        }
        .onAppear {
            addSampleGames()
        }
    }
    
    func editButton(for game: CodeBreaker) -> some View {
        Button("Edit", systemImage: "pencil") {
            gameToEdit = game
        }
    }
    
    var addButton: some View {
        Button("Add Game", systemImage: "plus") {
            gameToEdit = CodeBreaker(name: "Untitled", pegChoices: [.red, .blue])
        }
        .sheet(isPresented: showGameEditor) {
            gameEditor
        }
    }
    
    @ViewBuilder
    var gameEditor: some View {
        if let gameToEdit {
            let copyOfGameToEdit = CodeBreaker(name: gameToEdit.name, pegChoices: gameToEdit.pegChoices)
            
            GameEditor(game: copyOfGameToEdit)  {
                if games.contains(gameToEdit) {
                    modelContext.delete(gameToEdit)
                }
                
                modelContext.insert(copyOfGameToEdit)
            }
        }
    }
    
    var showGameEditor: Binding<Bool> {
        Binding<Bool> {
            gameToEdit != nil
        } set: { newValue in
            if !newValue {
                gameToEdit = nil
            }
        }
    }
    
    func deleteButton(for game: CodeBreaker) -> some View {
        Button("Delete", systemImage: "minus.circle", role: .destructive) {
            withAnimation {
                modelContext.delete(game)
            }
        }
    }
    
    
    //  { game in return true }
    func addSampleGames() {
        let fetchDescriptor = FetchDescriptor<CodeBreaker>()
//            predicate: Predicate.true,
//            sortBy: [SortDescriptor<CodeBreaker>.init(\.name)]
//        )
//        
//        do {
//            let result = try modelContext.fetch(fetchDescriptor)
//            
//            if result.count == 0 {
//                modelContext.insert(CodeBreaker(name: "Mastermind", pegChoices: [.red, .blue, .green, .yellow]))
//                modelContext.insert(CodeBreaker(name: "Earth Tones", pegChoices: [.orange, .brown, .black, .yellow, .green]))
//                modelContext.insert(CodeBreaker(name: "Undersea", pegChoices: [.blue, .indigo, .cyan]))
//    //            selection = games[Int.random(in: 0..<games.count)]
//            }
//        } catch {
//            print("had a problem counting games: \(error.localizedDescription)")
//        }
        
        let result = try? modelContext.fetch(fetchDescriptor)
        let reultCount = try? modelContext.fetchCount(fetchDescriptor) // efficiently more, it jut returns an Int

        if result?.count == 0 {
            modelContext.insert(CodeBreaker(name: "Mastermind", pegChoices: [.red, .blue, .green, .yellow]))
            modelContext.insert(CodeBreaker(name: "Earth Tones", pegChoices: [.orange, .brown, .black, .yellow, .green]))
            modelContext.insert(CodeBreaker(name: "Undersea", pegChoices: [.blue, .indigo, .cyan]))
//            selection = games[Int.random(in: 0..<games.count)]
        }

    }
}

//#Preview {
//    GameList()
//}
