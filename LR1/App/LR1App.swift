//
//  LR1App.swift
//  LR1
//
//  Created by Герман Василевич on 14.02.26.
//

import SwiftUI
import Combine

@main
struct LR1App: App {
    init() {
        UserManager.shared.createAdminIfNeeded()
    }
    
    @State private var currentScene: AppState = .login
    
    let coreDataManager = CoreDataManager.shared
    
    let timer = Timer.publish(every: 600, on: .main, in: .common).autoconnect()

    
    var body: some Scene {
        WindowGroup {
            Group {
                switch currentScene {
                case .login:
                    LoginView(appState: $currentScene)
                case .registration:
                    RegistrationView(appState: $currentScene)
                case .main:
                    MainView(appState: $currentScene)
                        .environment(\.managedObjectContext, coreDataManager.context)
                }
            }
            .animation(.easeIn, value: currentScene)
            .onReceive(timer) { _ in
                BankManager.shared.refreshAllDepositPercent()
            }
            .onAppear {
                BankManager.shared.refreshAllDepositPercent()
            }
        }
    }
}
