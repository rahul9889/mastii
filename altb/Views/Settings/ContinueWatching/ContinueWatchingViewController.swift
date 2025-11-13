//
//  ContinueWatchingViewController.swift
//  altb
//
//  Created by Rajeev Sharma on 30/09/22.
//

import UIKit

class ContinueWatchingViewController: UIViewController {
    @IBOutlet weak var topMenuBG: UIView!
    @IBOutlet weak var viewSelectAll : UIView!
    @IBOutlet weak var buttonSelectAll : UIButton!
    @IBOutlet weak var tableView : UITableView!
    @IBOutlet weak var buttonDelete : UIButton!
    
    @IBOutlet weak var videoViewStack : UIStackView!
	
	var isLoading = false
	var OffSetCount = 0
	var MaxCount = 10
    var cIds = Array<String>()
	
	var layout = "rectangle_16x9"
    var continueWatchList = Array<ModelContentRecommended>()
    
    var selectedIndicies : [Int] = []
    override func viewDidLoad() {
        super.viewDidLoad()
        
        viewSelectAll.isHidden = true
        buttonDelete.isHidden = true

        self.navigationController?.navigationBar.topItem?.backButtonTitle = ""
        self.navigationController?.navigationBar.tintColor = UIColor(hex: 0xF2F2F2)
        self.navigationItem.titleView = Utils.navigationTitle(title: "CONTINUE WATCHING")
        buttonDelete.layer.cornerRadius = 7;
        
        let cell = UINib(nibName: "VideoTableCell", bundle: nil)
        tableView.register(cell, forCellReuseIdentifier: "VideoTableCell")
        
//        if ( downloadList.count > 0 ){
//            videoViewStack.isHidden = false
//        }
//        else {
//            videoViewStack.isHidden = true
//        }
        
//        let codeSegmented = CustomSegmentedControl(frame: CGRect(x: 0, y: 0, width: self.view.frame.width, height: topMenuBG.frame.height - 2), buttonTitle: ["Shows","Movies", "Comedy"])
//        codeSegmented.backgroundColor = .clear
//        codeSegmented.delegate = self
//        topMenuBG.addSubview(codeSegmented)
        
        if Network.reachability?.status == .unreachable
        {
//            let alert = UIAlertController(title: AppMessages.kNoNetworkTitle, message: AppMessages.kNoNetworkMessage, preferredStyle: UIAlertController.Style.alert)
//            alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler: nil))
//            self.present(alert, animated: true, completion: nil)
            let storyboard = UIStoryboard(name: "Login", bundle: nil)
            let vc = storyboard.instantiateViewController(withIdentifier: "NoNetworkMessagePopUpViewController") as! NoNetworkMessagePopUpViewController
            //vc.modalPresentationStyle = .fullScreen
            vc.viewController = self
                self.present(vc, animated: true)
            return
        }

        DispatchQueue.global(qos: .background).async {

            // Background Thread
			if let id = Globals.loggedInUser?.id {
				
				HTTPRequests.getContinueWatchingList(reAuthorizeForExpiredToken: true, u_id: "\(id)", offset:"\(self.OffSetCount)", maxCount: "\(self.MaxCount)", completion: { response in
					if let res = response as? ModelContinueWatching {
						
						print("ContinueWatchingViewController viewDidLoad - \(res.content)")
						if ( res.content.count < self.MaxCount) {
							self.isLoading = true
						}
						self.continueWatchList.removeAll()
						self.continueWatchList.append(contentsOf: res.content)
						DispatchQueue.main.async {
                            UIView.performWithoutAnimation {
                                self.tableView.reloadData()
                                self.tableView.beginUpdates()
                                self.tableView.endUpdates()
                            }
						}
					}
				})
			}

            DispatchQueue.main.async {
                // Run UI Updates
            }
        }
    }
    
    @IBAction func selectAllItems(_ button : UIButton) {
        
        selectedIndicies.removeAll()
		for i in 0...(self.continueWatchList.count - 1) {
            selectedIndicies.append(i)
        }
        print("selectedIndicies - \(selectedIndicies)")
        self.buttonDelete.setTitle("Delete selected (\(selectedIndicies.count))", for: .normal)
        UIView.performWithoutAnimation {
            self.tableView.reloadData()
            self.tableView.beginUpdates()
            self.tableView.endUpdates()
        }
    }
    
    @IBAction func deleteSelectedItems(_ button : UIButton) {
        print("no any function work here")
        
    }
	
	
	func loadMoreData() {
		
		if !self.isLoading {
			self.isLoading = true
			
			self.OffSetCount = self.continueWatchList.count
		
			if let userId = Globals.loggedInUser?.id {
				HTTPRequests.getContinueWatchingList(reAuthorizeForExpiredToken: true, u_id: "\(userId)", offset:"\(self.OffSetCount)", maxCount: "\(self.MaxCount)", completion: { response in
					if let res = response as? ModelContinueWatching {
						
						print("ContinueWatchingViewController viewDidLoad - \(res.content)")
						if ( res.content.count < self.MaxCount) {
							self.isLoading = true
						}
						self.continueWatchList.append(contentsOf: res.content)
						DispatchQueue.main.async {
                            UIView.performWithoutAnimation {
                                self.tableView.reloadData()
                                self.tableView.beginUpdates()
                                self.tableView.endUpdates()
                            }
						}
					}
				})
			}
		}
	}
}

extension ContinueWatchingViewController : CustomSegmentedControlDelegate {
    func change(to index: Int) {
        print("Next index is - \(index)")
		self.isLoading = false
    }
}

extension ContinueWatchingViewController : UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
		return self.continueWatchList.count
    }
    
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
		if let tableCell = cell as? VideoTableCell {
			
			if ( self.selectedIndicies.contains(indexPath.row)) {
					cell.isSelected = true
				tableCell.buttonSelect.setImage(UIImage(named: "fill-tick"), for: .normal)
			}
			else {
				cell.isSelected = false
				tableCell.buttonSelect.setImage(UIImage(named: "outline-gray"), for: .normal)
			}
		}
		if indexPath.row == self.continueWatchList.count - 1 && self.isLoading == false {
			self.loadMoreData()
		}
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        if let cell = tableView.dequeueReusableCell(withIdentifier: "VideoTableCell", for: indexPath) as? VideoTableCell {
            cell.viewController = self
			cell.viewFreeEp.isHidden = true
			cell.imagePremium.isHidden = true
			
			let cont = self.continueWatchList[indexPath.row]
			cell.labelTitle.text = cont.title
			cell.labelDetail.text = cont.des
			cell.labelDuration.text = cont.duration
            if let genre = cont.genre {
                cell.labelCategory.text = genre.map{$0.genre_name}.joined(separator: ", ")
            }
            else {
                cell.labelCategory.text = ""

            }
			if let duration = cont.play_duration {
				let times = cont.duration.split(separator: ":")
				if times.count == 3 {
					let time = Float(times[0])! * 3600 + Float(times[1])! * 60 + Float(times[2])!
					let value = (Float(duration) ?? 0) / time
					cell.progressBar.progress = value
					cell.progressBar.isHidden = false
				}
			}
            if let layout_thumbs = cont.layout_thumbs {
                if let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: layout_thumbs, layout: layout) {
                    
                    if (layout == "circle") {
                        DispatchQueue.main.async {
                            cell.imageThumb.layer.cornerRadius = cell.imageThumb.frame.size.height / 2.0
                        }
                    }
                    cell.imageThumb.setImageWithURLAlamofire(imagePath, placeholderImageName: "masti-placeholder1 (1)")
                }
            }

            return cell
        }
        else {
            let cell = UITableViewCell(style: .default, reuseIdentifier: nil)
            cell.backgroundColor = UIColor.red
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        print("didSelectRowAt - \(indexPath.row)")
        tableView.deselectRow(at: indexPath, animated: true)
		if let contentDetail = UIStoryboard(name: "Home", bundle: nil).instantiateViewController(withIdentifier: "ContentDetailViewController") as? ContentDetailViewController {
			
			contentDetail.contentId = self.continueWatchList[indexPath.row].id
			
			self.navigationController?.pushViewController(contentDetail, animated: true)
		}
    }
    
    func selectionChangedAt(_ indexPath : IndexPath, selected: Bool) {
        print("itemSelectedAt - \(indexPath), selected - \(selected)")
		selectedIndicies.removeAll()
        if ( selected ){
            selectedIndicies.append(indexPath.row)
        }
//        else {
//            if let ind = selectedIndicies.firstIndex(of: indexPath.row) {
//             selectedIndicies.remove(at: ind)
//            }
//        }
        
        print("selectedIndicies - \(selectedIndicies)")
        
        if ( self.selectedIndicies.count == 0) {
            self.buttonDelete.isHidden = true
            self.viewSelectAll.isHidden = true
            tableView.allowsSelection = true
            self.buttonDelete.setTitle("Delete selected", for: .normal)
        }
        else {
            self.buttonDelete.isHidden = false
            self.viewSelectAll.isHidden = false
            tableView.allowsSelection = false
            self.buttonDelete.setTitle("Delete selected (\(selectedIndicies.count))", for: .normal)
        }
//        UIView.performWithoutAnimation {
//            self.tableView.reloadSections(IndexSet(integer: 0), with: .automatic)
//            self.tableView.beginUpdates()
//            self.tableView.endUpdates()
//        }
    }
}

