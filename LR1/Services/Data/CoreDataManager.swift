class CoreDataManager {
    static let shared = CoreDataManager()
    
    let persistentContainer: NSPersistentContainer
    
    private init() {
        persistentContainer = NSPersistentContainer(name: "Model")
        persistentContainer.loadPersistentStores { (description, error) in
            if let error = error {
                fatalError("Database loading error \(error)")
            }
        }
    }
    
    var context: NSManagedObjectContext {
        return persistentContainer.viewContext
    }
        
    func save() {
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                print("Database save error: \(error)")
            }
        }
    }
    
    func findObject(by uriString: String) -> NSManagedObject? {
        guard let url = URL(string: uriString),
              let objectID = persistentContainer.persistentStoreCoordinator.managedObjectID(forURIRepresentation: url) else {
            return nil
        }
        
        return try? context.existingObject(with: objectID)
    }
      
    //===================================================================
    
    
    func deleteAllCoreData() {
        let request: NSFetchRequest<User> = User.fetchRequest()
        do {
            let users = try context.fetch(request)
            users.forEach { context.delete($0) }
            save()
            print("CoreData cleared")
        } catch {
            print(error)
        }
    }
    
    func clearDatabase() {
        let entities = persistentContainer.managedObjectModel.entities
        
        for entity in entities {
            guard let entityName = entity.name else { continue }
            let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: entityName)
            let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
            
            do {
                try context.execute(deleteRequest)
            } catch {
                print("Ошибка при очистке сущности \(entityName): \(error)")
            }
        }
        
        // После массового удаления нужно сохранить контекст и сбросить его,
        // чтобы UI узнал об изменениях
        save()
        context.reset()
    }
    //===================================================================
}
