import SwiftUI
import Foundation
import UIKit

struct NativeGroceryItem: Identifiable, Codable {
    var id = UUID()
    var name: String
    var quantity = 1
    var upc: String? = nil
    var price: Decimal? = nil
    var imageURL: String? = nil

    enum CodingKeys: String, CodingKey { case id, name, quantity, upc, price, imageURL }
    init(id: UUID = UUID(), name: String, quantity: Int = 1, upc: String? = nil, price: Decimal? = nil, imageURL: String? = nil) {
        self.id = id; self.name = name; self.quantity = quantity; self.upc = upc; self.price = price; self.imageURL = imageURL
    }
    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        id = try values.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        name = try values.decode(String.self, forKey: .name)
        quantity = try values.decodeIfPresent(Int.self, forKey: .quantity) ?? 1
        upc = try values.decodeIfPresent(String.self, forKey: .upc)
        price = try values.decodeIfPresent(Decimal.self, forKey: .price)
        imageURL = try values.decodeIfPresent(String.self, forKey: .imageURL)
    }
}
private struct KrogerProducts: Decodable {
    struct Product: Decodable, Identifiable {
        struct Item: Decodable { struct Price: Decodable { let regular: Double? }; let price: Price? }
        struct Image: Decodable {
            struct Size: Decodable { let size: String?; let url: String? }
            let perspective: String?
            let sizes: [Size]?
        }
        let images: [Image]?
        let productId: String?
        let upc: String?
        let description: String?
        let items: [Item]?
        var id: String { productId ?? upc ?? description ?? "unknown" }
        var regularPrice: Decimal? { items?.first?.price?.regular.map { Decimal($0) } }
        var thumbnailURL: String? {
            let candidates = images ?? []
            let preferred = candidates.first(where: { ($0.perspective ?? "").lowercased() == "front" }) ?? candidates.first
            return preferred?.sizes?.sorted { ($0.size ?? "") < ($1.size ?? "") }.compactMap(\.url).first(where: { $0.hasPrefix("https://") })
        }
    }
    let data: [Product]
}
private struct KrogerLocations: Decodable {
    struct Location: Decodable, Identifiable {
        struct Address: Decodable { let addressLine1: String?; let city: String?; let state: String? }
        let locationId: String; let name: String?; let address: Address?
        var id: String { locationId }
        var title: String { [name,address?.addressLine1,address?.city,address?.state].compactMap{$0}.joined(separator:" · ") }
    }
    let data: [Location]
}
struct NativeGroceriesView: View {
    @EnvironmentObject private var authentication: NativeAuthenticationController
    @Environment(\.openURL) private var openURL
    @State private var items = Self.load()
    @AppStorage("native.groceries.list.v1") private var sharedItemsJSON = "[]"
    @AppStorage("native.kroger.pendingIngredientBatch.v1") private var pendingIngredientBatchJSON = "[]"
    @AppStorage("native.kroger.zip.v1") private var zip = ""
    @AppStorage("native.kroger.storeID.v1") private var storeID = ""
    @State private var term = ""
    @State private var stores: [KrogerLocations.Location] = []
    @State private var products: [KrogerProducts.Product] = []
    @State private var busy = false
    @State private var error: String?
    @State private var addName = ""
    @State private var showAdd = false
    @State private var showReview = false
    @State private var showNativeSignIn = false
    @State private var pendingKrogerConnect = false
    @State private var krogerConnected = false
    @State private var cartModality = "PICKUP"
    @State private var showCartConfirmation = false
    @State private var processingIngredientBatch = false
    @State private var ingredientBatchMessage: String?
    private static let key = "native.groceries.list.v1"
    private static func load() -> [NativeGroceryItem] {
        if let json = UserDefaults.standard.string(forKey: key),
           let decoded = try? JSONDecoder().decode([NativeGroceryItem].self, from: Data(json.utf8)) {
            return decoded
        }
        if let data = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode([NativeGroceryItem].self, from: data) {
            return decoded
        }
        return []
    }
    private func save() {
        guard let data = try? JSONEncoder().encode(items),
              let json = String(data: data, encoding: .utf8) else { return }
        UserDefaults.standard.set(data, forKey: Self.key)
        sharedItemsJSON = json
    }
    private func syncSharedGroceryList(_ json: String) {
        guard let data = json.data(using: .utf8),
              let decoded = try? JSONDecoder().decode([NativeGroceryItem].self, from: data) else { return }
        if decoded.map(\.id) != items.map(\.id) || decoded.map(\.name) != items.map(\.name) {
            items = decoded
            UserDefaults.standard.set(data, forKey: Self.key)
        }
    }
    private var total: Decimal { items.reduce(.zero) { $0 + ($1.price ?? .zero) * Decimal($1.quantity) } }
    private var bronze: Color { Color(red:0.73,green:0.56,blue:0.37) }
    private var panel: Color { Color.white.opacity(0.055) }
    var body: some View {
        ScrollView {
            VStack(alignment:.leading,spacing:20) {
                VStack(alignment:.leading,spacing:8) {
                    Text("MY LIFE OS  /  GROCERIES").font(.caption.weight(.semibold)).tracking(2).foregroundStyle(bronze)
                    Text("The weekly shop, made simple.").font(.system(size:35,design:.serif)).foregroundStyle(Color(red:0.94,green:0.89,blue:0.82))
                    Text("Build your list and check prices at your selected Kroger store.").font(.subheadline).foregroundStyle(.secondary)
                }
                VStack(alignment:.leading,spacing:12) {
                    HStack { heading("YOUR KROGER STORE","storefront"); Spacer(); if krogerConnected { Label("Connected",systemImage:"checkmark.circle.fill").font(.caption).foregroundStyle(.green) } }
                    HStack {
                        Button { Task { await beginKrogerConnect() } } label: { Label(krogerConnected ? "Reconnect Kroger" : "Connect Kroger",systemImage:"link") }.buttonStyle(.borderedProminent).tint(bronze).disabled(busy)
                        if krogerConnected { Button("Disconnect") { Task { await disconnectKroger() } }.buttonStyle(.bordered).tint(.red) }
                    }
                    HStack {
                        TextField("ZIP code",text:$zip).keyboardType(.numberPad).textFieldStyle(.roundedBorder).frame(maxWidth:160)
                        Button("Find stores") { Task { await findStores() } }.buttonStyle(.borderedProminent).tint(bronze).disabled(zip.count != 5 || busy)
                    }
                    if !stores.isEmpty {
                        Picker("Store",selection:$storeID) {
                            Text("Choose a store").tag("")
                            ForEach(stores) { Text($0.title).tag($0.locationId) }
                        }.tint(.white)
                    } else { Text("Choose a store for local product search and pricing.").font(.caption).foregroundStyle(.secondary) }
                }.padding(18).background(panel,in:RoundedRectangle(cornerRadius:16))
                VStack(alignment:.leading,spacing:12) {
                    heading("FIND PRODUCTS","magnifyingglass")
                    HStack {
                        TextField("Search Kroger products",text:$term).textFieldStyle(.roundedBorder).onSubmit { Task { await search() } }
                        Button { Task { await search() } } label: { Image(systemName:"arrow.right") }.buttonStyle(.borderedProminent).tint(bronze).disabled(storeID.isEmpty || term.isEmpty || busy)
                    }
                    ForEach(products) { product in
                        HStack(spacing:12) {
                            GroceryProductThumbnail(urlString: product.thumbnailURL, size: 68)
                            VStack(alignment:.leading, spacing:4) {
                                Text(product.description ?? "Kroger product").foregroundStyle(.white).lineLimit(2)
                                Text(product.regularPrice.map(Self.money) ?? "Price unavailable").font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer(minLength: 8)
                            Button("Add") { add(product) }.buttonStyle(.bordered).tint(bronze)
                        }.padding(.vertical,6)
                    }
                    if products.isEmpty { Text("Search results appear here after selecting a store.").font(.caption).foregroundStyle(.secondary) }
                }.padding(18).background(panel,in:RoundedRectangle(cornerRadius:16))
                VStack(alignment:.leading,spacing:12) {
                    HStack { heading("GROCERY LIST","basket"); Spacer(); Button("Add item") { addName="";showAdd=true } }
                    if items.isEmpty { Text("Your grocery list is ready when you are.").foregroundStyle(.secondary) }
                    ForEach(items) { item in
                        HStack(spacing:12) {
                            GroceryProductThumbnail(urlString: item.imageURL, size: 58)
                            VStack(alignment:.leading, spacing:4) {
                                Text(item.name).foregroundStyle(.white).lineLimit(2)
                                if let price=item.price { Text(Self.money(price)).font(.caption).foregroundStyle(.secondary) }
                            }
                            Spacer(minLength: 6)
                            Button { change(item,-1) } label:{Image(systemName:"minus.circle")}.disabled(item.quantity<=1)
                            Text("\(item.quantity)").monospacedDigit()
                            Button { change(item,1) } label:{Image(systemName:"plus.circle")}
                            Button(role:.destructive) { items.removeAll{$0.id==item.id};save() } label:{Image(systemName:"trash")}
                        }.font(.subheadline)
                    }
                    HStack { Text("\(items.count) items"); Spacer(); Text("Estimated "+Self.money(total)).fontWeight(.semibold) }.font(.caption).foregroundStyle(.secondary)
                    Picker("Fulfillment",selection:$cartModality) { Text("Pickup").tag("PICKUP"); Text("Delivery").tag("DELIVERY"); Text("Shipping").tag("SHIP") }.pickerStyle(.segmented)
                    Button { showReview=true } label:{Label("Review Kroger cart",systemImage:"cart")}.buttonStyle(.borderedProminent).tint(bronze).disabled(items.isEmpty)
                }.padding(18).background(panel,in:RoundedRectangle(cornerRadius:16))
                if let ingredientBatchMessage { Text(ingredientBatchMessage).font(.footnote).foregroundStyle(.secondary) }
                if let error { Text(error).font(.footnote).foregroundStyle(.orange) }
            }.padding(24).frame(maxWidth:1000,alignment:.leading).frame(maxWidth:.infinity,alignment:.topLeading)
        }.background(Color(red:0.055,green:0.047,blue:0.05)).navigationTitle("Groceries")
        .sheet(isPresented:$showNativeSignIn) {
            NavigationStack { NativeSignInView().environmentObject(authentication) }
        }
        .sheet(isPresented:$showAdd) {
            NavigationStack {
                Form { TextField("Grocery item",text:$addName) }.navigationTitle("Add grocery")
                    .toolbar {
                        ToolbarItem(placement:.cancellationAction) { Button("Cancel"){showAdd=false} }
                        ToolbarItem(placement:.confirmationAction) {
                            Button("Add") {
                                let value=addName.trimmingCharacters(in:.whitespacesAndNewlines)
                                if !value.isEmpty { items.append(NativeGroceryItem(name:value));save() }
                                showAdd=false
                            }.disabled(addName.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty)
                        }
                    }
            }.presentationDetents([.medium])
        }
        .sheet(isPresented:$showReview) {
            NavigationStack {
                List {
                    Section("Review quantities") {
                        ForEach(items) { item in HStack { Text(item.name+" × \(item.quantity)"); Spacer(); Text(item.price.map{Self.money($0*Decimal(item.quantity))} ?? "—") } }
                    }
                    Section("Fulfillment") { Text(cartModality.capitalized) }
                    Section { Button("Confirm and add to Kroger cart") { showCartConfirmation=true }.disabled(!krogerConnected || items.contains(where:{$0.upc == nil})) }
                    if items.contains(where:{$0.upc == nil}) { Section { Text("Remove manually added items without a Kroger UPC before submitting.") } }
                    Section { HStack { Text("Estimated subtotal"); Spacer(); Text(Self.money(total)) } }
                }.navigationTitle("Cart review").toolbar { ToolbarItem(placement:.confirmationAction){Button("Done"){showReview=false}} }
            }.presentationDetents([.medium,.large])
        }
        .confirmationDialog("Add these items to your Kroger cart?", isPresented:$showCartConfirmation, titleVisibility:.visible) {
            Button("Confirm cart submission", role:.destructive) { Task { await submitCart() } }
            Button("Cancel", role:.cancel) {}
        } message: { Text("This will send the listed UPCs and quantities to your connected Kroger account.") }
        .task {
            if zip.count == 5 { await findStores() }
            await refreshKrogerStatus()
            await processPendingIngredientBatch()
        }
        .onChange(of: pendingIngredientBatchJSON) { _ in
            Task { await processPendingIngredientBatch() }
        }
        .onChange(of: storeID) { _ in Task { await processPendingIngredientBatch() } }
        .onChange(of: sharedItemsJSON) { newValue in syncSharedGroceryList(newValue) }
        .onReceive(authentication.$state) { state in
            if case .signedIn = state {
                Task {
                    await refreshKrogerStatus()
                    await processPendingIngredientBatch()
                    if pendingKrogerConnect {
                        pendingKrogerConnect = false
                        showNativeSignIn = false
                        await connectKroger()
                    }
                }
            } else {
                krogerConnected = false
            }
        }
        .onOpenURL { handleKrogerCallback($0) }
    }

    private func oauthURL() -> URL? { NativeRuntimeConfiguration.supabaseURL?.appendingPathComponent("functions/v1/kroger-oauth") }
    private func oauthRequest(action:String, payload:[String:Any] = [:]) async throws -> Data {
        guard let endpoint=oauthURL(), let token=try await authentication.authenticatedAccessToken(), let key=NativeRuntimeConfiguration.supabasePublishableKey else { throw URLError(.userAuthenticationRequired) }
        var request=URLRequest(url:endpoint); request.httpMethod="POST"; request.setValue(key,forHTTPHeaderField:"apikey"); request.setValue("Bearer "+token,forHTTPHeaderField:"Authorization"); request.setValue("application/json",forHTTPHeaderField:"Content-Type")
        var body=payload; body["action"]=action; request.httpBody=try JSONSerialization.data(withJSONObject:body)
        let (data,response)=try await URLSession.shared.data(for:request)
        guard let http=response as? HTTPURLResponse,(200..<300).contains(http.statusCode) else { throw URLError(.badServerResponse) }
        return data
    }
    private func beginKrogerConnect() async {
        do {
            guard let token = try await authentication.authenticatedAccessToken(), !token.isEmpty else {
                pendingKrogerConnect = true
                showNativeSignIn = true
                return
            }
            await connectKroger()
        } catch {
            pendingKrogerConnect = true
            showNativeSignIn = true
        }
    }

    private func connectKroger() async {
        await run { let data=try await oauthRequest(action:"start"); let result=try JSONDecoder().decode([String:String].self,from:data); guard let raw=result["authorization_url"],let url=URL(string:raw) else { throw URLError(.badURL) }; openURL(url) }
    }
    private func refreshKrogerStatus() async {
        do { let data=try await oauthRequest(action:"status"); let result=try JSONDecoder().decode(KrogerStatus.self,from:data); krogerConnected=result.connected } catch { krogerConnected=false }
    }
    private func disconnectKroger() async {
        do { _ = try await oauthRequest(action:"disconnect"); krogerConnected=false } catch { self.error="Unable to disconnect Kroger. Please try again." }
    }
    private func submitCart() async {
        let cart=items.compactMap { item -> [String:Any]? in guard let upc=item.upc else{return nil}; return ["upc":upc,"quantity":item.quantity,"modality":cartModality] }
        guard cart.count == items.count, !cart.isEmpty else { self.error="Every cart item must have a Kroger UPC."; return }
        do { _ = try await oauthRequest(action:"cart",payload:["items":cart]); showReview=false; error=nil } catch { self.error="Kroger could not add the items. Reconnect your account and try again." }
    }
    /// Resolve a recipe batch at the selected store, add confident UPC matches
    /// to the connected Kroger cart, and retain unmatched ingredients for review.
    private func processPendingIngredientBatch() async {
        guard !processingIngredientBatch,
              let requested = try? JSONDecoder().decode([String].self, from: Data(pendingIngredientBatchJSON.utf8)),
              !requested.isEmpty else { return }
        guard !storeID.isEmpty else {
            ingredientBatchMessage = "Choose your Kroger store in Groceries to match recipe ingredients."
            return
        }
        guard krogerConnected else {
            ingredientBatchMessage = "Connect Kroger in Groceries to automatically add recipe ingredients to your cart."
            return
        }
        processingIngredientBatch = true
        defer { processingIngredientBatch = false }
        ingredientBatchMessage = "Searching your selected Kroger store…"
        var matched: [NativeGroceryItem] = []
        var unmatched: [String] = []
        for raw in requested {
            let ingredient = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !ingredient.isEmpty, let target = url("products", ["term": ingredient, "locationId": storeID]) else {
                unmatched.append(ingredient)
                continue
            }
            do {
                let data = try await fetch(target)
                let candidates = try JSONDecoder().decode(KrogerProducts.self, from: data).data
                let normalized = ingredient.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
                let product = candidates.first { candidate in
                    guard let title = candidate.description, let upc = candidate.upc,
                          upc.count >= 8, upc.count <= 14, upc.allSatisfy({ $0.isNumber }) else { return false }
                    let name = title.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
                    return name.contains(normalized)
                }
                if let product, let upc = product.upc {
                    matched.append(NativeGroceryItem(name: product.description ?? ingredient, upc: upc, price: product.regularPrice, imageURL: product.thumbnailURL))
                } else { unmatched.append(ingredient) }
            } catch { unmatched.append(ingredient) }
        }
        do {
            if !matched.isEmpty {
                let cart = matched.compactMap { item -> [String: Any]? in
                    guard let upc = item.upc else { return nil }
                    return ["upc": upc, "quantity": item.quantity, "modality": cartModality]
                }
                guard cart.count == matched.count else { throw URLError(.cannotParseResponse) }
                _ = try await oauthRequest(action: "cart", payload: ["items": cart])
            }
            var updated = items
            for item in matched {
                if let index = updated.firstIndex(where: { $0.upc == item.upc }) {
                    updated[index].quantity = min(99, updated[index].quantity + item.quantity)
                    updated[index].price = item.price ?? updated[index].price
                    updated[index].imageURL = item.imageURL ?? updated[index].imageURL
                } else { updated.append(item) }
            }
            for name in unmatched where !updated.contains(where: { $0.name.localizedCaseInsensitiveCompare(name) == .orderedSame }) {
                updated.append(NativeGroceryItem(name: name))
            }
            items = updated
            save()
            pendingIngredientBatchJSON = "[]"
            ingredientBatchMessage = "Added \(matched.count) matched ingredient(s) to your Kroger cart. \(unmatched.count) need a manual match."
        } catch {
            ingredientBatchMessage = "Kroger could not add the matched ingredients. Your grocery list is saved for review."
            self.error = "Automatic Kroger cart update failed: \(error.localizedDescription)"
        }
    }

    private func handleKrogerCallback(_ url:URL) {
        guard url.scheme=="mylifeos",url.host=="kroger",url.path=="/callback" else{return}
        let status=URLComponents(url:url,resolvingAgainstBaseURL:false)?.queryItems?.first(where:{$0.name=="status"})?.value
        Task {
            await refreshKrogerStatus()
            if status == "connected" { await processPendingIngredientBatch() }
            else { self.error="Kroger sign-in did not complete. Please try again." }
        }
    }
    private struct KrogerStatus:Decodable { let connected:Bool }

    private func heading(_ title:String,_ icon:String)->some View { Label(title,systemImage:icon).font(.caption.weight(.semibold)).tracking(1.2).foregroundStyle(bronze) }
    private static func money(_ value:Decimal)->String { let f=NumberFormatter();f.numberStyle = .currency;return f.string(from:value as NSDecimalNumber) ?? "$0.00" }
    private func change(_ item:NativeGroceryItem,_ delta:Int) { guard let i=items.firstIndex(where:{$0.id==item.id}) else{return};items[i].quantity=min(99,max(1,items[i].quantity+delta));save() }
    private func add(_ product:KrogerProducts.Product) {
        let title=product.description ?? "Kroger product"
        if let i=items.firstIndex(where:{ (product.upc != nil && $0.upc==product.upc) || $0.name.localizedCaseInsensitiveCompare(title) == .orderedSame }) {
            items[i].quantity=min(99,items[i].quantity+1);items[i].price=product.regularPrice ?? items[i].price
            items[i].imageURL=product.thumbnailURL ?? items[i].imageURL
        } else { items.append(NativeGroceryItem(name:title,upc:product.upc,price:product.regularPrice,imageURL:product.thumbnailURL)) }
        save()
    }
    private func url(_ action:String,_ parameters:[String:String])->URL? {
        guard let base=NativeRuntimeConfiguration.supabaseURL,NativeRuntimeConfiguration.canAccessBackend else {self.error="Supabase project URL and publishable key are not configured.";return nil}
        var c=URLComponents(url:base.appendingPathComponent("functions/v1/kroger-catalog"),resolvingAgainstBaseURL:false)
        c?.queryItems=[URLQueryItem(name:"action",value:action)]+parameters.map{URLQueryItem(name:$0.key,value:$0.value)}
        return c?.url
    }
    private func fetch(_ url:URL) async throws->Data {
        guard let key=NativeRuntimeConfiguration.supabasePublishableKey else{throw URLError(.userAuthenticationRequired)}
        var r=URLRequest(url:url);r.setValue(key,forHTTPHeaderField:"apikey");r.setValue("Bearer "+key,forHTTPHeaderField:"Authorization")
        let (data,response)=try await URLSession.shared.data(for:r)
        guard let http=response as? HTTPURLResponse else { throw URLError(.badServerResponse) }
        guard (200..<300).contains(http.statusCode) else {
            let detail = String(data:data,encoding:.utf8) ?? "No response details"
            throw NSError(domain:"KrogerCatalog",code:http.statusCode,userInfo:[NSLocalizedDescriptionKey:"HTTP \(http.statusCode): "+String(detail.prefix(240))])
        }
        return data
    }
    private func findStores() async {
        guard zip.count == 5, zip.allSatisfy(\.isNumber) else { error = "Enter a valid five-digit ZIP code."; return }
        guard let target=url("locations",["zipCode":zip]) else{return}
        let previouslySelectedStore = storeID
        stores = []
        await run {
            let data = try await fetch(target)
            stores = try JSONDecoder().decode(KrogerLocations.self,from:data).data
            storeID = stores.first(where: { $0.locationId == previouslySelectedStore })?.locationId
                ?? stores.first?.locationId ?? ""
            if stores.isEmpty { storeID = ""; error = "No Kroger stores were returned for ZIP code \(zip). Try a nearby ZIP code." }
        }
    }
    private func search() async {
        guard let target=url("products",["term":term,"locationId":storeID]) else{return}
        await run { let data=try await fetch(target);products=try JSONDecoder().decode(KrogerProducts.self,from:data).data }
    }
    private func run(_ work:() async throws->Void) async {
        busy=true;error=nil;defer{busy=false}
        do { try await work() } catch {
            self.error = "Kroger request failed: \(error.localizedDescription)"
        }
    }
}


private struct GroceryProductThumbnail: View {
    let urlString: String?
    let size: CGFloat

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10).fill(Color.white.opacity(0.08))
            if let urlString, let url = URL(string: urlString), url.scheme == "https" {
                AsyncImage(url: url, transaction: Transaction(animation: .easeInOut(duration: 0.2))) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().scaledToFit().padding(5)
                    case .empty, .failure:
                        Image(systemName: "basket").font(.title3).foregroundStyle(Color.white.opacity(0.45))
                    @unknown default:
                        Image(systemName: "basket").foregroundStyle(Color.white.opacity(0.45))
                    }
                }
            } else {
                Image(systemName: "basket").font(.title3).foregroundStyle(Color.white.opacity(0.45))
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .accessibilityLabel("Product image")
    }
}
