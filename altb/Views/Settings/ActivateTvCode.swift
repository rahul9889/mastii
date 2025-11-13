//
//  ActivateTvCode.swift
//  altb
//
//  Created by Rajeev on 02/11/22.
//

import UIKit


protocol ActivateTvCodeDelegate:AnyObject {
    func deleteContinueWatching(confirm : Bool)
    func addContentToWatchList(confirm : Bool)
    func removeContentToWatchList(confirm : Bool)
}


class ActivateTvCode: UIViewController {
    @IBOutlet weak var textField: UITextField!
    @IBOutlet weak var buttonCancel: UIButton!
    @IBOutlet weak var buttonSubmit: UIButton!
    
    weak var delegate:ActivateTvCodeDelegate?
    
    var moveHome : Bool = false
    var message : String = ""
    override func viewDidLoad() {
        super.viewDidLoad()

        configureView()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        self.textField.becomeFirstResponder()
    }
    
    func configureView(){
        
        self.view.backgroundColor = UIColor.black.withAlphaComponent(0.8)
        self.view.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(dismissView)))
    }
    
    @objc func dismissView(){
        self.view.endEditing(true)
        self.dismiss(animated: false) {
            if self.moveHome == true {
                DispatchQueue.main.async {
                    SceneDelegate.getSceneDelegate().showDashboard()
                }
            }
        }
    }

    
    @IBAction func cancelButtonPressed(_ button : UIButton) {
        
        self.dismissView()
    }
    
    
    @IBAction func submitButtonPressed(_ button : UIButton) {
       
        print("submitButtonPressed")
        self.view.endEditing(true)
        if let userId = Globals.loggedInUser?.id {
            
            if let code = self.textField.text  {
                
                DispatchQueue.global().async {
                    HomeRequest().validateTvActivationCode(userId: "\(userId)", code: code) { result, error in
                        if ( result == true) {
                            Utils.showMessagePop(message: "Successful", type: 2)
                        }
                        else if let err = error {
                            Utils.showMessagePop(message: err, type: 1)
                        }
                    }
                }
            }
        }
        else {
            print("not logged in")
        }
    }
}
