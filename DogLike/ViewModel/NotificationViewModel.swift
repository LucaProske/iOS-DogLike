//
//  NotificationViewModel.swift
//  DogLike
//
//  Created by Luca Proske on 08.04.25.
//

import Foundation
import UserNotifications
@MainActor
class NotificationViewModel: ObservableObject {
    @Published var errorMessage: String?
    @Published var notificationsAllowed = false
    
    private let notificationCenter = UNUserNotificationCenter.current()
    
    func requestNotificationAuth() {
        Task {
            do {
                let result = try await self.notificationCenter.requestAuthorization(options: [.badge, .alert, .sound])
                self.notificationsAllowed = result
                if result {
                    scheduleNotifaction()
                }
            } catch {
                print("Berechtigungsabfrage fehlgeschlagen")
                self.errorMessage = "Berechtigungsabfrage fehlgeschlagen"
            }
        }
    }
    func scheduleNotifaction() {
        let content = UNMutableNotificationContent()
        content.title = "Erinnerung"
        content.body = "Vergessen sie nicht ihren Täglichen Bonus zu schnappen!"
        content.badge = 1
        content.sound = .defaultRingtone
        
        let dateComponents = DateComponents(hour: 10, minute: 0)
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let notificationRequest = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
        self.notificationCenter.add(notificationRequest)
    }
}
