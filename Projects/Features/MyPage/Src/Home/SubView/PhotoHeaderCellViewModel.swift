//
//  PhotoHeaderCellViewModel.swift
//  MyPage
//
//  Created by Kanghos on 6/6/24.
//

import Foundation
import UIKit

struct PhotoHeaderCellViewModel {
  enum CellType {
    case required
    case optional
  }
  var url: URL?
  var image: UIImage?
  let cellType: CellType
}
