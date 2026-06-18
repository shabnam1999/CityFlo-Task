//
//  ContentView.swift
//  GithubExplorerApp
//
//  Created by Shabnam on 18/06/26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationView {
            RepositorySearchView()
        }
        .navigationViewStyle(.stack)
    }
}

#Preview {
    ContentView()
}
