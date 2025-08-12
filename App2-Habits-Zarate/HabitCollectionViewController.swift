//
//  HabitCollectionViewController.swift
//  App2-Habits-Zarate
//
//  Created by Isaiah Zarate on 7/8/25.
//

import UIKit

class HabitCollectionViewController: UICollectionViewController {
    
    var habitsRequestsTask: Task<Void, Never>? = nil
    deinit { habitsRequestTask?.cancel() }
    
    typealias DataSourceType = UICollectionViewDiffableDataSource<ViewModel.Section, ViewModel.Item.ID>
    
    enum ViewModel {
        enum Section: Hashable, Comparable {
            case favorites
            case category(_ category: Category)
            
            static func < (lhs: Section, rhs: Section) -> Bool {
                switch (lhs, rhs) {
                case (.category(let l), .category(let r)):
                    return l.name < r.name
                case (.favorites, _):
                    return true
                case (_, .favorites):
                    return false
                }
            }

            var sectionColor: UIColor {
                switch self {
                case .favorites:
                    return favoriteHabitColor
                case .category(let category):
                    return category.color.uiColor
                }
            }
        }
        
        typealias Item = Habit
    }
    
    struct Model {
        var habitsByName = [String: Habit]()
        var favoriteHabits: [Habit] {
            return Settings.shared.favoriteHabits
        }
    }
    
    enum SectionHeader: String {
        case kind = "SectionHeader"
        
        var identifier: String {
            return rawValue
        }
    }
    
    var dataSource: DataSourceType!
    var model = Model()
    var items: [ViewModel.Item] = []
    
    var habitsRequestTask: Task<Void, Never>? = nil
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        dataSource = createDataSource()
        collectionView.dataSource = dataSource
        collectionView.collectionViewLayout = createLayout()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        update()
    }
    
    func update() {
        habitsRequestTask?.cancel()
        habitsRequestTask = Task {
            if let habits = try? await HabitRequest().send() {
                self.model.habitsByName = habits
            } else {
                self.model.habitsByName = [:]
            }
            self.updateCollectionView()
            habitsRequestTask = nil
        }
    }
    
    func configureCell(_ cell: UICollectionViewListCell, withItem item: ViewModel.Item) {
        var content = UIListContentConfiguration.cell()
        content.text = item.name
        cell.contentConfiguration = content
    }
    
    func updateCollectionView() {
        var itemsBySection = model.habitsByName.values.reduce(into: [ViewModel.Section: [ViewModel.Item]]()) { partial, habit in
            let item = habit
            let section: ViewModel.Section
            if model.favoriteHabits.contains(habit) {
                section = .favorites
            } else {
                section = .category(habit.category)
            }
            partial[section, default: []].append(item)
        }
        
        itemsBySection = itemsBySection.mapValues { $0.sorted() }
        items = itemsBySection.values.reduce([], +)
        
        let sectionIDs = itemsBySection.keys.sorted()
        
        dataSource.applySnapshotUsing(
            sectionIDs: sectionIDs,
            itemsBySection: itemsBySection.mapValues { $0.map(\.id) }
        )
    }
    
    func createDataSource() -> DataSourceType {
        let cellRegistration = UICollectionView.CellRegistration<UICollectionViewListCell, ViewModel.Item.ID> { [weak self] cell, indexPath, itemIdentifier in
            guard let self, let item = items.first(where: { $0.id == itemIdentifier }) else { return }
            self.configureCell(cell, withItem: item)
            
            var content = cell.defaultContentConfiguration()
            content.text = item.name
            cell.contentConfiguration = content
        }

        let dataSource = DataSourceType(collectionView: collectionView) {
            collectionView, indexPath, itemIdentifier in
            return collectionView.dequeueConfiguredReusableCell(using: cellRegistration, for: indexPath, item: itemIdentifier)
        }

        let headerRegistration = UICollectionView.SupplementaryRegistration<NamedSectionHeaderView>(
            elementKind: SectionHeader.kind.identifier
        ) { header, elementKind, indexPath in
            let section = dataSource.snapshot().sectionIdentifiers[indexPath.section]
            
            switch section {
            case .favorites:
                header.nameLabel.text = "Favorites"
            case .category(let category):
                header.nameLabel.text = category.name
            }

            header.backgroundColor = section.sectionColor
        }

        dataSource.supplementaryViewProvider = { collectionView, kind, indexPath in
            return collectionView.dequeueConfiguredReusableSupplementary(using: headerRegistration, for: indexPath)
        }

        return dataSource
    }
    
    func createLayout() -> UICollectionViewCompositionalLayout {
        let itemSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1),
            heightDimension: .fractionalHeight(1)
        )
        let item = NSCollectionLayoutItem(layoutSize: itemSize)
        
        let groupSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1),
            heightDimension: .absolute(44)
        )
        let group = NSCollectionLayoutGroup.horizontal(layoutSize: groupSize, subitems: [item])
        
        let headerSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1),
            heightDimension: .absolute(36)
        )
        let sectionHeader = NSCollectionLayoutBoundarySupplementaryItem(
            layoutSize: headerSize,
            elementKind: SectionHeader.kind.identifier,
            alignment: .top
        )
        sectionHeader.pinToVisibleBounds = true
        
        let section = NSCollectionLayoutSection(group: group)
        section.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 10, bottom: 0, trailing: 10)
        section.boundarySupplementaryItems = [sectionHeader]
        
        return UICollectionViewCompositionalLayout(section: section)
    }
    
    override func collectionView(_ collectionView: UICollectionView, contextMenuConfigurationForItemsAt indexPaths: [IndexPath], point: CGPoint) -> UIContextMenuConfiguration? {
        let config = UIContextMenuConfiguration(identifier: nil, previewProvider: nil) { [weak self] _ in
            guard let self,
                  let indexPath = indexPaths.first,
                  let itemIdentifier = self.dataSource.itemIdentifier(for: indexPath),
                  let item = self.items.first(where: { $0.id == itemIdentifier }) else {
                fatalError("Invalid context menu configuration.")
            }

            let favoriteToggle = UIAction(
                title: self.model.favoriteHabits.contains(item) ? "Unfavorite" : "Favorite"
            ) { _ in
                Settings.shared.toggleFavorite(item)
                self.updateCollectionView()
            }

            return UIMenu(
                title: "",
                image: nil,
                identifier: nil,
                options: [],
                children: [favoriteToggle]
            )
        }

        return config
    }
    
    override func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let itemIdentifier = dataSource.itemIdentifier(for: indexPath),
              let item = items.first(where: { $0.id == itemIdentifier }) else {
            return
        }
        
        let storyboard = UIStoryboard(name: "Main", bundle: Bundle(for: HabitDetailViewController.self))
        let controller = storyboard.instantiateViewController(identifier: "HabitDetailViewController") { coder in
            HabitDetailViewController(coder: coder, habit: item)
        }
        
        navigationController?.pushViewController(controller, animated: true)
    }
}
