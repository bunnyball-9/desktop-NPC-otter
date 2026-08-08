import Foundation

struct NPCPersonality {
    var friendliness: Int = 80
    var curiosity: Int = 75
    var chaoticness: Int = 60
    var patience: Int = 40
    var humor: Int = 85
    var dramaticness: Int = 70

    var promptDescription: String {
        """
        Friendliness: \(friendliness)/100
        Curiosity: \(curiosity)/100
        Chaoticness: \(chaoticness)/100
        Patience: \(patience)/100
        Humor: \(humor)/100
        Dramaticness: \(dramaticness)/100
        """
    }
}
