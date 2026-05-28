import UIKit

final class SearchViewController: UIViewController {
    var onPlaceSelected: ((Place) -> Void)?

    private let viewModel: SearchViewModel
    private let searchBar = UISearchBar()
    private let tableView = UITableView()
    private let messageLabel = UILabel()

    init(viewModel: SearchViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Search"
        view.backgroundColor = .systemBackground
        buildUI()
        bindViewModel()
    }

    private func buildUI() {
        searchBar.placeholder = "Search destination"
        searchBar.delegate = self
        searchBar.autocapitalizationType = .words
        searchBar.returnKeyType = .search

        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "Cell")

        messageLabel.text = "Type cafe, restaurant, hospital, petrol pump..."
        messageLabel.textColor = .secondaryLabel
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0
        messageLabel.font = .systemFont(ofSize: 15)

        view.addSubview(searchBar)
        view.addSubview(tableView)
        view.addSubview(messageLabel)

        searchBar.translatesAutoresizingMaskIntoConstraints = false
        tableView.translatesAutoresizingMaskIntoConstraints = false
        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            searchBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            searchBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            searchBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            tableView.topAnchor.constraint(equalTo: searchBar.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            messageLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            messageLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            messageLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            messageLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32)
        ])
    }

    private func bindViewModel() {
        viewModel.onResultsUpdated = { [weak self] _ in
            self?.tableView.reloadData()
            self?.updateMessage()
        }

        viewModel.onLoadingChanged = { [weak self] isLoading in
            self?.messageLabel.text = isLoading ? "Searching nearby places..." : nil
            self?.messageLabel.isHidden = isLoading == false
        }

        viewModel.onError = { [weak self] message in
            self?.messageLabel.text = message
            self?.messageLabel.isHidden = false
        }
    }

    private func updateMessage() {
        if viewModel.isShowingRecentSearches {
            messageLabel.text = "Type cafe, restaurant, hospital, petrol pump..."
            messageLabel.isHidden = false
        } else if viewModel.results.isEmpty {
            messageLabel.text = "No places found. Try another keyword."
            messageLabel.isHidden = false
        } else {
            messageLabel.isHidden = true
        }
    }
}

extension SearchViewController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        viewModel.search(query: searchText)
    }

    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
        viewModel.search(query: searchBar.text ?? "")
    }
}

extension SearchViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.isShowingRecentSearches ? viewModel.recentSearches.count : viewModel.results.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath)
        var content = cell.defaultContentConfiguration()

        if viewModel.isShowingRecentSearches {
            content.text = viewModel.recentSearches[indexPath.row]
            content.secondaryText = "Recent search"
        } else {
            let place = viewModel.results[indexPath.row]
            content.text = place.name
            content.secondaryText = place.address
        }

        cell.contentConfiguration = content
        cell.accessoryType = .disclosureIndicator
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)

        if viewModel.isShowingRecentSearches {
            let query = viewModel.recentSearches[indexPath.row]
            searchBar.text = query
            viewModel.search(query: query)
        } else {
            onPlaceSelected?(viewModel.results[indexPath.row])
        }
    }
}

