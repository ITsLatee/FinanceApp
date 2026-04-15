import UIKit

struct UserData: Identifiable {
    var id: String = UUID().uuidString
    let phoneNumber: String
    let password: String
    let name: String
}
