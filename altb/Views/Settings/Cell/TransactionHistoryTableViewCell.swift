//
//  TransactionHistoryTableViewCell.swift
//  altb
//
//  Created by Rajeev Sharma on 03/10/22.
//

import UIKit
/*
 "id": "849930",
     "order_id": "2656",
     "order_date": "2022-09-13 13:06:24",
     "payment_status": "Pending",
     "payment_mode": "Stripe",
     "trans_id": "pi_3LhTfQSBgM0qHjcR039Xnz4H_secret_rKPILn5fgHtNrgnfDFvYmRxDb",
     "package": "Annual"
   },
 */
class TransactionHistoryTableViewCell: UITableViewCell {
    @IBOutlet weak var packageName: UILabel!
    @IBOutlet weak var packageCost: UILabel!
    @IBOutlet weak var packageOrderId: UILabel!
    @IBOutlet weak var packageExpDate: UILabel!
    @IBOutlet weak var packageStatue: UILabel!
    @IBOutlet weak var downloadReceipt: UIButton!
    @IBOutlet weak var packageStatueBg: UIView!
    
    var invoiceURL : String?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    @IBAction func downloadPaymentReceipt(_ button : UIButton) {
        guard let invoiceUrl = invoiceURL else {return}

        Utils.downloadfile(invoice_url: invoiceUrl, completion: {(success, fileLocationURL) in
            if success {
                debugPrint("File downloaded")
            } else {
                DispatchQueue.main.async {
                    Utils.showAlert(message: "File can't be downloaded", completion: nil)
                }
                debugPrint("File can't be downloaded")
            }
        })
    }
}
