import Foundation

// Port de data/model/ShoppingModels.kt (généré depuis les sources Kotlin, noms de types/propriétés/clés JSON identiques).
// Convention : propriété Kotlin nullable => Optional ; non-null avec valeur par défaut => valeur par défaut appliquée au décodage ;
// non-null sans défaut => requis. Décodage tolérant (Int/Double/String/Bool ambigus) via ModelSupport.

struct BoutiqueDto: Codable, Hashable, Identifiable {
    var id: String
    var name: String
    var address: String?
    var whatsappPublicNumber: String?

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case address
        case whatsappPublicNumber = "whatsapp_public_number"
    }

    init(id: String = "", name: String = "", address: String? = nil, whatsappPublicNumber: String? = nil) {
        self.id = id
        self.name = name
        self.address = address
        self.whatsappPublicNumber = whatsappPublicNumber
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = c.lv(.id, String.self) ?? ""
        name = c.lv(.name, String.self) ?? ""
        address = c.lv(.address, String.self)
        whatsappPublicNumber = c.lv(.whatsappPublicNumber, String.self)
    }
}

struct BoutiquesResponse: Codable, Hashable {
    var success: Bool
    var boutiques: [BoutiqueDto]
    var message: String?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case boutiques
        case message
        case error
    }

    init(success: Bool = false, boutiques: [BoutiqueDto] = [], message: String? = nil, error: String? = nil) {
        self.success = success
        self.boutiques = boutiques
        self.message = message
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = c.lv(.success, Bool.self) ?? false
        boutiques = c.lv(.boutiques, [BoutiqueDto].self) ?? []
        message = c.lv(.message, String.self)
        error = c.lv(.error, String.self)
    }
}

struct BoutiqueResponse: Codable, Hashable {
    var success: Bool
    var boutique: BoutiqueDto?
    var message: String?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case boutique
        case message
        case error
    }

    init(success: Bool = false, boutique: BoutiqueDto? = nil, message: String? = nil, error: String? = nil) {
        self.success = success
        self.boutique = boutique
        self.message = message
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = c.lv(.success, Bool.self) ?? false
        boutique = c.lv(.boutique, BoutiqueDto.self)
        message = c.lv(.message, String.self)
        error = c.lv(.error, String.self)
    }
}

struct CreateBoutiqueRequest: Codable, Hashable {
    var name: String
    var address: String?
    var whatsappPublicNumber: String?

    enum CodingKeys: String, CodingKey {
        case name
        case address
        case whatsappPublicNumber = "whatsapp_public_number"
    }
}

struct ProductVariationDto: Codable, Hashable {
    var color: String
    var stock: Int

    enum CodingKeys: String, CodingKey {
        case color
        case stock
    }

    init(color: String = "", stock: Int = 0) {
        self.color = color
        self.stock = stock
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        color = c.lv(.color, String.self) ?? ""
        stock = c.lv(.stock, Int.self) ?? 0
    }
}

struct ShippingRateDto: Codable, Hashable {
    var country: String
    var province: String
    var rate: Double

    enum CodingKeys: String, CodingKey {
        case country
        case province
        case rate
    }

    init(country: String = "CD", province: String = "", rate: Double = 0.0) {
        self.country = country
        self.province = province
        self.rate = rate
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        country = c.lv(.country, String.self) ?? "CD"
        province = c.lv(.province, String.self) ?? ""
        rate = c.lv(.rate, Double.self) ?? 0.0
    }
}

struct PromotionalPackageDto: Codable, Hashable {
    var quantity: Int
    var price: Double

    enum CodingKeys: String, CodingKey {
        case quantity
        case price
    }

    init(quantity: Int = 0, price: Double = 0.0) {
        self.quantity = quantity
        self.price = price
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        quantity = c.lv(.quantity, Int.self) ?? 0
        price = c.lv(.price, Double.self) ?? 0.0
    }
}

struct ProductDetailsDto: Codable, Hashable {
    var brand: String?
    var model: String?
    var memory: String?
    var isbn10: String?
    var isbn13: String?
    var pdfUrl: String?
    var sourceUrl: String?
    var audioUrl: String?

    enum CodingKeys: String, CodingKey {
        case brand
        case model
        case memory
        case isbn10
        case isbn13
        case pdfUrl
        case sourceUrl
        case audioUrl
    }

    init(brand: String? = nil, model: String? = nil, memory: String? = nil, isbn10: String? = nil, isbn13: String? = nil, pdfUrl: String? = nil, sourceUrl: String? = nil, audioUrl: String? = nil) {
        self.brand = brand
        self.model = model
        self.memory = memory
        self.isbn10 = isbn10
        self.isbn13 = isbn13
        self.pdfUrl = pdfUrl
        self.sourceUrl = sourceUrl
        self.audioUrl = audioUrl
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        brand = c.lv(.brand, String.self)
        model = c.lv(.model, String.self)
        memory = c.lv(.memory, String.self)
        isbn10 = c.lv(.isbn10, String.self)
        isbn13 = c.lv(.isbn13, String.self)
        pdfUrl = c.lv(.pdfUrl, String.self)
        sourceUrl = c.lv(.sourceUrl, String.self)
        audioUrl = c.lv(.audioUrl, String.self)
    }
}

struct ProductSellerDto: Codable, Hashable, Identifiable {
    var id: String?
    var walletId: String?
    var name: String?
    var countryCode: String?

    enum CodingKeys: String, CodingKey {
        case id
        case walletId
        case name
        case countryCode
    }

    init(id: String? = nil, walletId: String? = nil, name: String? = nil, countryCode: String? = nil) {
        self.id = id
        self.walletId = walletId
        self.name = name
        self.countryCode = countryCode
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = c.lv(.id, String.self)
        walletId = c.lv(.walletId, String.self)
        name = c.lv(.name, String.self)
        countryCode = c.lv(.countryCode, String.self)
    }
}

struct ProductBoutiqueRefDto: Codable, Hashable, Identifiable {
    var id: String?
    var name: String?
    var address: String?
    var whatsappPublicNumber: String?

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case address
        case whatsappPublicNumber
    }

    init(id: String? = nil, name: String? = nil, address: String? = nil, whatsappPublicNumber: String? = nil) {
        self.id = id
        self.name = name
        self.address = address
        self.whatsappPublicNumber = whatsappPublicNumber
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = c.lv(.id, String.self)
        name = c.lv(.name, String.self)
        address = c.lv(.address, String.self)
        whatsappPublicNumber = c.lv(.whatsappPublicNumber, String.self)
    }
}

struct ProductDto: Codable, Hashable, Identifiable {
    var id: String
    var name: String
    var description: String
    var image: String?
    var images: [String]
    var purchasePrice: Double?
    var sellingPrice: Double
    var currency: String
    var weight: Double
    var shippingRates: [ShippingRateDto]
    var promotionalPackages: [PromotionalPackageDto]
    var variations: [ProductVariationDto]
    var barcode: String?
    var stock: Int
    var categoryId: String
    var boutiqueId: String?
    var boutiqueName: String?
    var boutique: ProductBoutiqueRefDto?
    var isPublic: Bool
    var details: ProductDetailsDto?
    var seller: ProductSellerDto?
    var viewCount: Int
    var orderCount: Int
    var commentCount: Int
    var reviewCount: Int
    var ratingAverage: Double
    var createdAt: String?

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case description
        case image
        case images
        case purchasePrice
        case sellingPrice
        case currency
        case weight
        case shippingRates
        case promotionalPackages
        case variations
        case barcode
        case stock
        case categoryId
        case boutiqueId
        case boutiqueName
        case boutique
        case isPublic
        case details
        case seller
        case viewCount
        case orderCount
        case commentCount
        case reviewCount
        case ratingAverage
        case createdAt
    }

    init(id: String = "", name: String = "", description: String = "", image: String? = nil, images: [String] = [], purchasePrice: Double? = nil, sellingPrice: Double = 0.0, currency: String = "USD", weight: Double = 1.0, shippingRates: [ShippingRateDto] = [], promotionalPackages: [PromotionalPackageDto] = [], variations: [ProductVariationDto] = [], barcode: String? = nil, stock: Int = 0, categoryId: String = "cat-vetements", boutiqueId: String? = nil, boutiqueName: String? = nil, boutique: ProductBoutiqueRefDto? = nil, isPublic: Bool = true, details: ProductDetailsDto? = nil, seller: ProductSellerDto? = nil, viewCount: Int = 0, orderCount: Int = 0, commentCount: Int = 0, reviewCount: Int = 0, ratingAverage: Double = 0.0, createdAt: String? = nil) {
        self.id = id
        self.name = name
        self.description = description
        self.image = image
        self.images = images
        self.purchasePrice = purchasePrice
        self.sellingPrice = sellingPrice
        self.currency = currency
        self.weight = weight
        self.shippingRates = shippingRates
        self.promotionalPackages = promotionalPackages
        self.variations = variations
        self.barcode = barcode
        self.stock = stock
        self.categoryId = categoryId
        self.boutiqueId = boutiqueId
        self.boutiqueName = boutiqueName
        self.boutique = boutique
        self.isPublic = isPublic
        self.details = details
        self.seller = seller
        self.viewCount = viewCount
        self.orderCount = orderCount
        self.commentCount = commentCount
        self.reviewCount = reviewCount
        self.ratingAverage = ratingAverage
        self.createdAt = createdAt
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = c.lv(.id, String.self) ?? ""
        name = c.lv(.name, String.self) ?? ""
        description = c.lv(.description, String.self) ?? ""
        image = c.lv(.image, String.self)
        images = c.lv(.images, [String].self) ?? []
        purchasePrice = c.lv(.purchasePrice, Double.self)
        sellingPrice = c.lv(.sellingPrice, Double.self) ?? 0.0
        currency = c.lv(.currency, String.self) ?? "USD"
        weight = c.lv(.weight, Double.self) ?? 1.0
        shippingRates = c.lv(.shippingRates, [ShippingRateDto].self) ?? []
        promotionalPackages = c.lv(.promotionalPackages, [PromotionalPackageDto].self) ?? []
        variations = c.lv(.variations, [ProductVariationDto].self) ?? []
        barcode = c.lv(.barcode, String.self)
        stock = c.lv(.stock, Int.self) ?? 0
        categoryId = c.lv(.categoryId, String.self) ?? "cat-vetements"
        boutiqueId = c.lv(.boutiqueId, String.self)
        boutiqueName = c.lv(.boutiqueName, String.self)
        boutique = c.lv(.boutique, ProductBoutiqueRefDto.self)
        isPublic = c.lv(.isPublic, Bool.self) ?? true
        details = c.lv(.details, ProductDetailsDto.self)
        seller = c.lv(.seller, ProductSellerDto.self)
        viewCount = c.lv(.viewCount, Int.self) ?? 0
        orderCount = c.lv(.orderCount, Int.self) ?? 0
        commentCount = c.lv(.commentCount, Int.self) ?? 0
        reviewCount = c.lv(.reviewCount, Int.self) ?? 0
        ratingAverage = c.lv(.ratingAverage, Double.self) ?? 0.0
        createdAt = c.lv(.createdAt, String.self)
    }
}

struct ShoppingContextResponse: Codable, Hashable {
    var success: Bool
    var country: String?
    var countryCode: String?
    var boutiques: [BoutiqueDto]
    var products: [ProductDto]
    var message: String?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case country
        case countryCode
        case boutiques
        case products
        case message
        case error
    }

    init(success: Bool = false, country: String? = nil, countryCode: String? = nil, boutiques: [BoutiqueDto] = [], products: [ProductDto] = [], message: String? = nil, error: String? = nil) {
        self.success = success
        self.country = country
        self.countryCode = countryCode
        self.boutiques = boutiques
        self.products = products
        self.message = message
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = c.lv(.success, Bool.self) ?? false
        country = c.lv(.country, String.self)
        countryCode = c.lv(.countryCode, String.self)
        boutiques = c.lv(.boutiques, [BoutiqueDto].self) ?? []
        products = c.lv(.products, [ProductDto].self) ?? []
        message = c.lv(.message, String.self)
        error = c.lv(.error, String.self)
    }
}

struct ProductResponse: Codable, Hashable {
    var success: Bool
    var product: ProductDto?
    var reference: String?
    var country: String?
    var countryCode: String?
    var message: String?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case product
        case reference
        case country
        case countryCode
        case message
        case error
    }

    init(success: Bool = false, product: ProductDto? = nil, reference: String? = nil, country: String? = nil, countryCode: String? = nil, message: String? = nil, error: String? = nil) {
        self.success = success
        self.product = product
        self.reference = reference
        self.country = country
        self.countryCode = countryCode
        self.message = message
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = c.lv(.success, Bool.self) ?? false
        product = c.lv(.product, ProductDto.self)
        reference = c.lv(.reference, String.self)
        country = c.lv(.country, String.self)
        countryCode = c.lv(.countryCode, String.self)
        message = c.lv(.message, String.self)
        error = c.lv(.error, String.self)
    }
}

struct ProductReferenceResponse: Codable, Hashable {
    var success: Bool
    var reference: String
    var productId: String
    var name: String?
    var barcode: String?
    var message: String?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case reference
        case productId
        case name
        case barcode
        case message
        case error
    }

    init(success: Bool = false, reference: String = "", productId: String = "", name: String? = nil, barcode: String? = nil, message: String? = nil, error: String? = nil) {
        self.success = success
        self.reference = reference
        self.productId = productId
        self.name = name
        self.barcode = barcode
        self.message = message
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = c.lv(.success, Bool.self) ?? false
        reference = c.lv(.reference, String.self) ?? ""
        productId = c.lv(.productId, String.self) ?? ""
        name = c.lv(.name, String.self)
        barcode = c.lv(.barcode, String.self)
        message = c.lv(.message, String.self)
        error = c.lv(.error, String.self)
    }
}

struct PublishProductRequest: Codable, Hashable {
    var name: String
    var description: String
    var categoryId: String
    var boutiqueId: String
    var purchasePrice: Double?
    var sellingPrice: Double
    var barcode: String?
    var images: [String] = []
    var isPublic: Bool = true
    var weight: Double = 1.0
    var stock: Int = 1
    var variations: [ProductVariationDto] = []
    var shippingRates: [ShippingRateDto] = []
    var promotionalPackages: [PromotionalPackageDto] = []
    var details: ProductDetailsDto?

    enum CodingKeys: String, CodingKey {
        case name
        case description
        case categoryId
        case boutiqueId
        case purchasePrice
        case sellingPrice
        case barcode
        case images
        case isPublic
        case weight
        case stock
        case variations
        case shippingRates
        case promotionalPackages
        case details
    }
}

struct PublicCatalogResponse: Codable, Hashable {
    var success: Bool
    var userId: String?
    var storeId: String?
    var count: Int
    var products: [ProductDto]
    var message: String?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case userId
        case storeId
        case count
        case products
        case message
        case error
    }

    init(success: Bool = false, userId: String? = nil, storeId: String? = nil, count: Int = 0, products: [ProductDto] = [], message: String? = nil, error: String? = nil) {
        self.success = success
        self.userId = userId
        self.storeId = storeId
        self.count = count
        self.products = products
        self.message = message
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = c.lv(.success, Bool.self) ?? false
        userId = c.lv(.userId, String.self)
        storeId = c.lv(.storeId, String.self)
        count = c.lv(.count, Int.self) ?? 0
        products = c.lv(.products, [ProductDto].self) ?? []
        message = c.lv(.message, String.self)
        error = c.lv(.error, String.self)
    }
}

struct GenericShoppingResponse: Codable, Hashable {
    var success: Bool
    var reference: String?
    var message: String?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case reference
        case message
        case error
    }

    init(success: Bool = false, reference: String? = nil, message: String? = nil, error: String? = nil) {
        self.success = success
        self.reference = reference
        self.message = message
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = c.lv(.success, Bool.self) ?? false
        reference = c.lv(.reference, String.self)
        message = c.lv(.message, String.self)
        error = c.lv(.error, String.self)
    }
}

struct ProductCategoryItem: Codable, Hashable, Identifiable {
    var id: String
    var nameFr: String
    var iconName: String

    enum CodingKeys: String, CodingKey {
        case id
        case nameFr
        case iconName
    }

    init(id: String, nameFr: String, iconName: String) {
        self.id = id
        self.nameFr = nameFr
        self.iconName = iconName
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.req(.id, String.self)
        nameFr = try c.req(.nameFr, String.self)
        iconName = try c.req(.iconName, String.self)
    }
}

// Categories catalog (ProductCategoryItem est généré ci-dessus ; `Identifiable` via `id`).
let SHOPPING_CATEGORIES: [ProductCategoryItem] = [
    ProductCategoryItem(id: "cat-vetements", nameFr: "Vêtements & Mode", iconName: "Checkroom"),
    ProductCategoryItem(id: "cat-electronique", nameFr: "Électronique & Téléphonie", iconName: "Devices"),
    ProductCategoryItem(id: "cat-alimentaire", nameFr: "Alimentation & Boissons", iconName: "Fastfood"),
    ProductCategoryItem(id: "cat-beaute", nameFr: "Beauté & Cosmétiques", iconName: "Spa"),
    ProductCategoryItem(id: "cat-maison", nameFr: "Maison & Décoration", iconName: "Home"),
    ProductCategoryItem(id: "cat-livre", nameFr: "Livres & Médias", iconName: "MenuBook"),
    ProductCategoryItem(id: "cat-divers", nameFr: "Divers & Accessoires", iconName: "Category")
]
