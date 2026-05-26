//
//  AuthManager.swift
//  Netflix Clone
//

import Foundation
import FirebaseAuth

final class AuthManager {
    
    static let shared = AuthManager()
    
    private init() {}
    
    // MARK: - Register
    
    func register(
        email: String,
        password: String,
        completion: @escaping (Result<User, Error>) -> Void
    ) {
        Auth.auth().createUser(withEmail: email, password: password) { result, error in
            
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let user = result?.user else {
                completion(.failure(AuthError.unknown))
                return
            }
            
            completion(.success(user))
        }
    }
    
    // MARK: - Login
    
    func login(
        email: String,
        password: String,
        completion: @escaping (Result<User, Error>) -> Void
    ) {
        Auth.auth().signIn(withEmail: email, password: password) { result, error in
            
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let user = result?.user else {
                completion(.failure(AuthError.unknown))
                return
            }
            
            completion(.success(user))
        }
    }
    
    // MARK: - Reset Password
    
    func resetPassword(
        email: String,
        completion: @escaping (Result<Void, Error>) -> Void
    ) {
        Auth.auth().sendPasswordReset(withEmail: email) { error in
            
            if let error = error {
                completion(.failure(error))
                return
            }
            
            completion(.success(()))
        }
    }
    
    // MARK: - Logout
    
    func logout() -> Bool {
        do {
            try Auth.auth().signOut()
            return true
        } catch {
            print("LOGOUT ERROR:", error.localizedDescription)
            return false
        }
    }
    
    // MARK: - Current User
    
    var currentUser: User? {
        return Auth.auth().currentUser
    }
    
    var isLoggedIn: Bool {
        return Auth.auth().currentUser != nil
    }
}

enum AuthError: Error {
    case unknown
}
