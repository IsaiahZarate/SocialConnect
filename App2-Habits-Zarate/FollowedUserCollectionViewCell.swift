//
//  FollowedUserCollectionViewCell.swift
//  App2-Habits-Zarate
//
//  Created by Isaiah Zarate on 7/12/25.
//

import UIKit

class FollowedUserCollectionViewCell: UICollectionViewCell {

    @IBOutlet var primaryTextLabel: UILabel!
    @IBOutlet var secondaryTextLabel: UILabel!
    @IBOutlet var separatorLineView: UIView!
    @IBOutlet var separatorLineHeightConstraint: NSLayoutConstraint!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        separatorLineHeightConstraint.constant = 1 / UITraitCollection.current.displayScale
    }
}
