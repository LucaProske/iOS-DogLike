import Foundation
import UserNotifications

@MainActor
class DogViewModel: ObservableObject {
    
    @Published var dogImageURL: URL?
    
    @Published var likeCount = 0
    @Published var dislikeCount = 0
    
    @Published var breedName = ""
    private let notificationCenter = UNUserNotificationCenter.current()
    private var repository: DogRepositoryProtocol
    
    init(repository: DogRepositoryProtocol = DogRepository()) {
        self.repository = repository
        fetchRandomDogImage()
    }
    
    func fetchRandomDogImage() {
        Task {
            do {
                let url = try await repository.fetchRandomDogImage()
                if let breedName = extractBreedName(from: url.absoluteString) {
                    self.breedName = breedName
                } else {
                    breedName = "No Breed found"
                }
                dogImageURL = url
            } catch {
                print("Error while loading: \(error)")
            }
        }
    }
    
    func likeAction() {
        likeCount += 1
        fetchRandomDogImage()
        checkLikeDislikeCount(count: likeCount, type: "geliked")
    }
    
    func dislikeAction() {
        dislikeCount += 1
        fetchRandomDogImage()
        checkLikeDislikeCount(count: dislikeCount, type: "gedisliked")
    }
    
    func extractBreedName(from urlString: String) -> String? {
        let searchKeyword = "breeds/"

        guard let range = urlString.range(of: searchKeyword) else {
            return nil
        }
        
        let substringFromBreed = urlString[range.upperBound...]
        var breed = ""
        for char in substringFromBreed {
            if char == "/" {
                break
            }
            breed.append(char)
        }
        
        return breed.isEmpty ? nil : breed
    }
    
    func greeting(name: String) -> String {
        return "Welcome to DogLike, \(name)!"
    }
    func checkLikeDislikeCount(count: Int, type: String) {
        if count > 0 && count.isMultiple(of: 10) {
            milestoneNotification(message: "Du hast gerade \(count) Hunde \(type)!")
        }
    }
    func milestoneNotification(message: String) {
        let content = UNMutableNotificationContent()
        content.title = "🐕 Hunde-App Belohnung! 🏆"
        content.body = message
        content.sound = .defaultRingtone
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
        notificationCenter.add(request) { error in
            if let error = error {
                print("Fehler beim senden der Notification: \(error.localizedDescription)")
            } else {
                print("Message gesendet: \(message)")
            }
        }
    }
}
