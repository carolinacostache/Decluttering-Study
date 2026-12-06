//
//  TaskStatus.swift
//  Decluttering Study
//
//  Created by Carolina Costache on 03/12/2026.
//

import Foundation

enum TaskStatus: String, CaseIterable, Identifiable {
    case backlog
    case inProgress
    case review
    case done
    case todo
    
    var id:String{
        rawValue
    }
    
    var title: String{
        switch self{
        case .backlog:
            return "Backlog"
            
        case .inProgress:
            return "In progress"
            
        case .review:
            return "Review"
            
        case .done:
            return "Done"
            
        case .todo:
            return "TO DO"
        }
    }
}
