//
//  VoyageApp.swift
//  Voyage
//
//  Created by Joshua Levinson on 7/13/26.
//

import SwiftUI

@main
struct VoyageApp: App {
    @StateObject private var store = Store()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
        }
    }
}
