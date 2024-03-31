//
//  ProjectWidgetBundle.swift
//  ProjectWidget
//
//  Created by Bjoern Kaczmarek on 23/4/2023.
//

import WidgetKit
import SwiftUI

struct ProjectWidgetBundle: WidgetBundle {
    var body: some Widget {
        SimpleProjectWidget()
        ProjectWidgetLiveActivity()
    }
}
