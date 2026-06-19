import UIKit
import FreedomPaymentSdk

protocol FreedomPayViewControllerDelegate: AnyObject {
    func paymentDidFinish(status: String, transactionId: String?, error: String?)
}

class FreedomPayViewController: UIViewController {
    
    weak var delegate: FreedomPayViewControllerDelegate?
    
    private var paymentView: PaymentView!
    private var paymentParams: [String: Any] = [:]
    
    init(params: [String: Any]) {
        self.paymentParams = params
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.view.backgroundColor = .white
        
        // Initialize PaymentView programmatically
        paymentView = PaymentView()
        paymentView.translatesAutoresizingMaskIntoConstraints = false
        self.view.addSubview(paymentView)
        
        NSLayoutConstraint.activate([
            paymentView.topAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.topAnchor),
            paymentView.bottomAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.bottomAnchor),
            paymentView.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
            paymentView.trailingAnchor.constraint(equalTo: self.view.trailingAnchor)
        ])
        
        setupNavigation()
        startPaymentFlow()
    }
    
    private func setupNavigation() {
        // Add a cancel/close button on top
        let closeButton = UIButton(type: .system)
        closeButton.setTitle("Cancel", for: .normal)
        closeButton.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .medium)
        closeButton.addTarget(self, action: #selector(closeButtonTapped), for: .touchUpInside)
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        self.view.addSubview(closeButton)
        
        NSLayoutConstraint.activate([
            closeButton.topAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.topAnchor, constant: 8),
            closeButton.leadingAnchor.constraint(equalTo: self.view.leadingAnchor, constant: 16),
            closeButton.heightAnchor.constraint(equalToConstant: 44)
        ])
    }
    
    @objc private func closeButtonTapped() {
        delegate?.paymentDidFinish(status: "cancelled", transactionId: nil, error: "Payment cancelled by user")
        self.dismiss(animated: true, completion: nil)
    }
    
    private func startPaymentFlow() {
        let merchantId = paymentParams["merchantId"] as? String ?? ""
        let secretKey = paymentParams["secretKey"] as? String ?? ""
        let regionStr = paymentParams["region"] as? String ?? "KZ"
        
        let amount = paymentParams["amount"] as? Double ?? 0.0
        let currencyStr = paymentParams["currency"] as? String ?? "KZT"
        let orderId = paymentParams["orderId"] as? String ?? ""
        let userId = paymentParams["userId"] as? String ?? ""
        let description = paymentParams["description"] as? String ?? ""
        
        let language = paymentParams["language"] as? String ?? "ru"
        let testingMode = paymentParams["testingMode"] as? Bool ?? true
        let autoClearing = paymentParams["autoClearing"] as? Bool ?? true
        
        let userPhone = paymentParams["userPhone"] as? String
        let userEmail = paymentParams["userEmail"] as? String
        let userContactEmail = paymentParams["userContactEmail"] as? String
        
        let region: Region
        switch regionStr.lowercased() {
        case "uz": region = .uz
        case "kg": region = .kg
        default: region = .kz
        }
        
        let currency: Currency
        switch currencyStr.uppercased() {
        case "USD": currency = .USD
        case "EUR": currency = .EUR
        case "RUB": currency = .RUB
        case "UZS": currency = .UZS
        case "KGS": currency = .KGS
        default: currency = .KZT
        }
        
        let freedomApi = FreedomAPI.create(
            merchantId: merchantId,
            secretKey: secretKey,
            region: region
        )
        freedomApi.setPaymentView(paymentView)
        
        let userConfig = UserConfiguration(
            userPhone: userPhone,
            userEmail: userEmail,
            userContactEmail: userContactEmail
        )
        
        let operationalConfig = OperationalConfiguration(
            testingMode: testingMode,
            language: language,
            autoClearing: autoClearing
        )
        
        let config = SdkConfiguration(
            userConfiguration: userConfig,
            operationalConfiguration: operationalConfig
        )
        freedomApi.setConfiguration(config)
        
        let paymentRequest = StandardPaymentRequest(
            amount: amount,
            currency: currency,
            description: description,
            userId: userId,
            orderId: orderId
        )
        
        freedomApi.createPaymentPage(paymentRequest: paymentRequest) { [weak self] (result: FreedomResult<PaymentResponse>) in
            guard let self = self else { return }
            DispatchQueue.main.async {
                switch result {
                case .success(let response):
                    let paymentIdStr = String(describing: response.paymentId)
                    self.delegate?.paymentDidFinish(status: "success", transactionId: paymentIdStr, error: nil)
                    self.dismiss(animated: true, completion: nil)
                case .error(let error):
                    let errorMsg = error.localizedDescription
                    self.delegate?.paymentDidFinish(status: "failed", transactionId: nil, error: errorMsg)
                    self.dismiss(animated: true, completion: nil)
                }
            }
        }
    }
}
