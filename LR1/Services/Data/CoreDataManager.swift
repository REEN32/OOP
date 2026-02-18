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
    //===================================================================
}
