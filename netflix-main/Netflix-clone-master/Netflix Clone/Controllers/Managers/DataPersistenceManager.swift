//
//  DataPersistenceManager.swift
//  Netflix Clone
//

import Foundation
import UIKit
import CoreData
import FirebaseAuth

class DataPersistenceManager {
    
    enum DatabasError: Error {
        case failedToSaveData
        case failedToFetchData
        case failedToDeleteData
        case userNotLoggedIn
    }
    
    static let shared = DataPersistenceManager()
    
    private func currentUserId() -> String? {
        return Auth.auth().currentUser?.uid
    }
    
    // MARK: - Lưu phim yêu thích theo tài khoản
    
    func downloadTitleWith(
        model: Title,
        completion: @escaping (Result<Void, Error>) -> Void
    ) {
        guard let userId = currentUserId() else {
            completion(.failure(DatabasError.userNotLoggedIn))
            return
        }
        
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else {
            completion(.failure(DatabasError.failedToSaveData))
            return
        }
        
        let context = appDelegate.persistentContainer.viewContext
        
        // Kiểm tra phim đã có trong tài khoản này chưa
        let request: NSFetchRequest<TitleItem> = TitleItem.fetchRequest()
        request.predicate = NSPredicate(
            format: "id == %d AND userId == %@",
            Int64(model.id),
            userId
        )
        
        do {
            let existingItems = try context.fetch(request)
            
            if !existingItems.isEmpty {
                completion(.success(()))
                return
            }
        } catch {
            completion(.failure(DatabasError.failedToFetchData))
            return
        }
        
        let item = TitleItem(context: context)
        
        item.original_title = model.original_title
        item.id = Int64(model.id)
        item.original_name = model.original_name
        item.overview = model.overview
        item.media_type = model.media_type
        item.poster_path = model.poster_path
        item.release_date = model.release_date
        item.vote_count = Int64(model.vote_count)
        item.vote_average = model.vote_average
        
        // Dòng quan trọng: phim này thuộc tài khoản nào
        item.userId = userId
        
        do {
            try context.save()
            completion(.success(()))
        } catch {
            completion(.failure(DatabasError.failedToSaveData))
        }
    }
    
    // MARK: - Lấy danh sách phim yêu thích của tài khoản hiện tại
    
    func fetchingTitlesFromDataBase(
        completion: @escaping (Result<[TitleItem], Error>) -> Void
    ) {
        guard let userId = currentUserId() else {
            completion(.success([]))
            return
        }
        
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else {
            completion(.failure(DatabasError.failedToFetchData))
            return
        }
        
        let context = appDelegate.persistentContainer.viewContext
        
        let request: NSFetchRequest<TitleItem> = TitleItem.fetchRequest()
        
        request.predicate = NSPredicate(
            format: "userId == %@",
            userId
        )
        
        do {
            let titles = try context.fetch(request)
            completion(.success(titles))
        } catch {
            completion(.failure(DatabasError.failedToFetchData))
        }
    }
    
    // MARK: - Xóa phim yêu thích
    
    func deleteTitleWith(
        model: TitleItem,
        completion: @escaping (Result<Void, Error>) -> Void
    ) {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else {
            completion(.failure(DatabasError.failedToDeleteData))
            return
        }
        
        let context = appDelegate.persistentContainer.viewContext
        
        context.delete(model)
        
        do {
            try context.save()
            completion(.success(()))
        } catch {
            completion(.failure(DatabasError.failedToDeleteData))
        }
    }
}
