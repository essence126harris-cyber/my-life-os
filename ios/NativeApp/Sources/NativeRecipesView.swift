import SwiftUI

struct NativeRecipe: Identifiable, Codable, Hashable {
 let id:String; let name:String; let category:String; let cuisine:String; let time:String
 let ingredients:[String]; let steps:[String]; let sourceName:String; let sourceUrl:String
}
struct PlannedRecipe: Identifiable, Codable, Hashable {
 var id:String = UUID().uuidString
 let recipeID:String; let name:String; let date:String; let slot:String
}
enum RecipeData {
 static let all:[NativeRecipe] = (try? JSONDecoder().decode([NativeRecipe].self, from: Data(#"[{"id":"it-orzo","name":"Italian Chicken and Orzo","category":"Dinner","cuisine":"Italian","time":"30 min","ingredients":["chicken","orzo","cherry tomatoes","spinach","garlic","parmesan","basil"],"steps":["One-pan chicken and orzo with burst tomatoes, garlic, spinach, basil, and Parmesan."],"sourceName":"Well Plated","sourceUrl":"https://www.wellplated.com/chicken-and-orzo/"},{"id":"it-tuscan","name":"Creamy Tuscan Chicken","category":"Dinner","cuisine":"Italian","time":"30 min","ingredients":["chicken","spinach","sun-dried tomatoes","garlic","shallot","cream","Italian seasoning"],"steps":["Pan-seared chicken in a garlicky sun-dried tomato cream sauce with wilted spinach."],"sourceName":"Well Plated","sourceUrl":"https://www.wellplated.com/tuscan-chicken/"},{"id":"it-shells","name":"Spinach and Ricotta Stuffed Shells","category":"Dinner","cuisine":"Italian","time":"1 hr 15 min","ingredients":["jumbo pasta shells","ricotta","spinach","marinara sauce","mozzarella","parmesan"],"steps":["Baked pasta shells filled with ricotta and spinach, covered in marinara and cheese."],"sourceName":"Well Plated","sourceUrl":"https://www.wellplated.com/stuffed-shells/"},{"id":"it-saltimbocca","name":"Chicken Saltimbocca with Garlicky Greens","category":"Dinner","cuisine":"Italian","time":"30 min","ingredients":["chicken","prosciutto","sage","white wine","spinach","kale","garlic"],"steps":["Chicken cutlets with prosciutto, sage, and pan sauce; serve over sautéed greens."],"sourceName":"Well Plated","sourceUrl":"https://www.wellplated.com/chicken-saltimbocca/"},{"id":"it-pesto-pasta","name":"Chicken Pesto Pasta Bake","category":"Dinner","cuisine":"Italian","time":"50 min","ingredients":["chicken","penne pasta","basil pesto","spinach","cherry tomatoes","mozzarella","parmesan"],"steps":["A cozy pesto pasta bake with chicken, tomatoes, spinach, basil, and a cheesy top."],"sourceName":"Well Plated","sourceUrl":"https://www.wellplated.com/chicken-pesto-pasta/"},{"id":"it-turkey-meatballs","name":"Italian Turkey Meatballs in Tomato Sauce","category":"Dinner","cuisine":"Italian","time":"35 min","ingredients":["ground turkey","breadcrumbs","parmesan","parsley","egg","garlic","tomatoes"],"steps":["Juicy turkey meatballs simmered in tomato sauce; serve with pasta or a green salad."],"sourceName":"Skinnytaste","sourceUrl":"https://www.skinnytaste.com/skinny-italian-meatballs-turkey-1-p/"},{"id":"it-chicken-cacciatore","name":"Chicken Cacciatore","category":"Dinner","cuisine":"Italian","time":"50 min","ingredients":["chicken thighs","mushrooms","bell pepper","onion","crushed tomatoes","garlic","white wine","parsley"],"steps":["Brown chicken thighs, then sauté onion, pepper, mushrooms, and garlic.","Simmer everything in tomato sauce and white wine until the chicken is tender.","Finish with herbs and serve with pasta, polenta, or crusty bread."],"sourceName":"Well Plated","sourceUrl":"https://www.wellplated.com/chicken-cacciatore/"},{"id":"it-spicy-shrimp-pasta","name":"Spicy Shrimp Pasta","category":"Dinner","cuisine":"Italian","time":"30 min","ingredients":["shrimp","whole wheat spaghetti","broccoli","bell pepper","shallot","garlic","arrabbiata sauce","parmesan"],"steps":["Boil pasta until al dente.","Cook broccoli and peppers with shallot and garlic, then add arrabbiata sauce.","Add shrimp and cook until just opaque; toss with pasta and Parmesan."],"sourceName":"Well Plated","sourceUrl":"https://www.wellplated.com/spicy-shrimp-pasta/"},{"id":"it-eggplant-lasagna","name":"Eggplant Lasagna with Spinach Ricotta","category":"Dinner","cuisine":"Italian","time":"1 hr 30 min","ingredients":["eggplant","mushrooms","ricotta","spinach","marinara sauce","mozzarella","parmesan","basil"],"steps":["Roast sliced eggplant until tender.","Layer with mushroom marinara and a spinach-ricotta filling.","Top with mozzarella and bake until bubbling."],"sourceName":"Well Plated","sourceUrl":"https://www.wellplated.com/eggplant-lasagna/"},{"id":"it-zucchini-pizza-boats","name":"Zucchini Pizza Boats","category":"Dinner","cuisine":"Italian","time":"40 min","ingredients":["zucchini","pizza sauce","mozzarella","parmesan","Italian seasoning","basil","mushrooms","bell pepper"],"steps":["Halve zucchini lengthwise and scoop a shallow channel down the center.","Fill with pizza sauce, vegetables, and mozzarella.","Bake until zucchini is tender and cheese is golden; finish with basil."],"sourceName":"Well Plated","sourceUrl":"https://www.wellplated.com/zucchini-pizza-boats/"},{"id":"it-chicken-broccoli-ziti","name":"Chicken Broccoli Ziti","category":"Dinner","cuisine":"Italian","time":"30 min","ingredients":["chicken","ziti","broccoli","artichoke hearts","onion","garlic","milk","chicken broth","parmesan"],"steps":["Sear chicken and set aside.","Cook ziti in a light garlic milk-and-broth sauce, adding broccoli until tender.","Stir in artichokes, lemon, Parmesan, parsley, and chicken."],"sourceName":"Well Plated","sourceUrl":"https://www.wellplated.com/chicken-broccoli-ziti/"},{"id":"it-zucchini-ravioli","name":"Zucchini Ravioli","category":"Dinner","cuisine":"Italian","time":"1 hr","ingredients":["zucchini","ground turkey","ricotta","mozzarella","parmesan","marinara sauce","garlic","Italian seasoning"],"steps":["Slice zucchini into long thin ribbons.","Fill and fold ribbons around a seasoned ricotta and turkey mixture.","Nestle in marinara, top with cheese, and bake until tender."],"sourceName":"Well Plated","sourceUrl":"https://www.wellplated.com/zucchini-ravioli/"},{"id":"it-chicken-florentine","name":"Chicken Florentine","category":"Dinner","cuisine":"Italian","time":"55 min","ingredients":["chicken","spinach","sun-dried tomatoes","shallot","garlic","parmesan","half-and-half","flour"],"steps":["Lightly dredge and pan-sear chicken cutlets.","Make a silky garlic-Parmesan pan sauce with shallot and sun-dried tomatoes.","Fold in spinach, return chicken to the pan, and simmer until cooked through."],"sourceName":"Well Plated","sourceUrl":"https://www.wellplated.com/chicken-florentine/"},{"id":"mx-fajitas","name":"Chicken Fajitas with Peppers and Onions","category":"Dinner","cuisine":"Mexican","time":"30 min","ingredients":["chicken","bell peppers","onion","lime","orange juice","garlic","tortillas","avocado"],"steps":["Citrus-marinated chicken with charred peppers and onions, tortillas, avocado, and lime."],"sourceName":"RecipeTin Eats","sourceUrl":"https://www.recipetineats.com/chicken-fajitas/"},{"id":"mx-tacos","name":"Slow Cooker Chicken Tacos with Cabbage Slaw","category":"Dinner","cuisine":"Mexican","time":"4 hr 2 min","ingredients":["chicken","salsa","cumin","garlic powder","red cabbage","lime","cilantro","avocado","corn tortillas"],"steps":["Shredded salsa chicken in tortillas with crunchy lime-cilantro cabbage slaw."],"sourceName":"Skinnytaste","sourceUrl":"https://www.skinnytaste.com/slow-cooker-chicken-tacos/"},{"id":"mx-enchilada-skillet","name":"Cheesy Rotisserie Chicken Enchilada Skillet","category":"Dinner","cuisine":"Mexican","time":"30 min","ingredients":["rotisserie chicken","corn tortillas","enchilada sauce","black beans","onion","garlic","monterey jack","avocado"],"steps":["One-pan enchilada-inspired casserole with chicken, tortillas, sauce, beans, and melted cheese."],"sourceName":"Skinnytaste","sourceUrl":"https://www.skinnytaste.com/cheesy-rotisserie-chicken-enchilada-skillet/"},{"id":"mx-salmon-fajitas","name":"Sheet-Pan Salmon Fajitas","category":"Dinner","cuisine":"Mexican","time":"30 min","ingredients":["salmon","bell peppers","red onion","lime","smoked paprika","cumin","tortillas","avocado"],"steps":["Roast seasoned salmon with colorful fajita vegetables; serve with tortillas and a creamy topping."],"sourceName":"RecipeTin Eats","sourceUrl":"https://www.recipetineats.com/baked-salmon-fajita-spread/"},{"id":"mx-chicken-enchiladas","name":"Saucy Chicken Enchiladas","category":"Dinner","cuisine":"Mexican","time":"1 hr 5 min","ingredients":["chicken","tortillas","bell pepper","onion","refried beans","corn","enchilada sauce","cheese","cilantro"],"steps":["Rolled chicken and vegetable enchiladas baked under red sauce and melted cheese."],"sourceName":"RecipeTin Eats","sourceUrl":"https://www.recipetineats.com/chicken-enchiladas/"},{"id":"mx-turkey-meatballs","name":"Southwest Turkey Meatballs","category":"Dinner","cuisine":"Mexican","time":"25 min","ingredients":["ground turkey","jalapeno","cilantro","scallions","garlic","cumin","tomatillos"],"steps":["Oven-baked turkey meatballs seasoned with jalapeño, cilantro, scallions, and cumin."],"sourceName":"Skinnytaste","sourceUrl":"https://www.skinnytaste.com/southwest-turkey-meatballs-with-creamy/"},{"id":"mx-shrimp-fajitas","name":"Shrimp Fajitas with Peppers and Onions","category":"Dinner","cuisine":"Mexican","time":"30 min","ingredients":["shrimp","bell peppers","onion","garlic","lime","cilantro","chipotle chile powder","tortillas","avocado"],"steps":["Cook sliced peppers and onions until soft and caramelized.","Sear seasoned shrimp with garlic until just cooked.","Finish with lime and cilantro and serve with tortillas and avocado."],"sourceName":"Skinnytaste","sourceUrl":"https://www.skinnytaste.com/shrimp-fajitas/"},{"id":"mx-shrimp-diablo","name":"Mexican Shrimp Diablo","category":"Dinner","cuisine":"Mexican","time":"30 min","ingredients":["shrimp","fire-roasted tomatoes","chipotle in adobo","corn","zucchini","red onion","cilantro","lime","avocado"],"steps":["Blend tomatoes, cilantro, chipotle, and garlic into a smoky sauce.","Sauté corn, zucchini, and red onion until browned at the edges.","Simmer shrimp in the sauce and serve over the vegetables with lime and avocado."],"sourceName":"Skinnytaste","sourceUrl":"https://www.skinnytaste.com/mexican-shrimp-diablo/"},{"id":"mx-shrimp-quesadilla","name":"Shrimp Quesadillas","category":"Dinner","cuisine":"Mexican","time":"45 min","ingredients":["shrimp","flour tortillas","red onion","jalapeno","tomato","garlic","cilantro","cheese","lime"],"steps":["Sauté onion, garlic, jalapeño, and tomato.","Add chopped shrimp and cook until opaque; stir in cilantro.","Fill tortillas with shrimp and cheese, fold, and toast until crisp."],"sourceName":"Skinnytaste","sourceUrl":"https://www.skinnytaste.com/shrimp-quesadilla/"},{"id":"mx-shrimp-tostadas","name":"Grilled Shrimp Tostadas","category":"Dinner","cuisine":"Mexican","time":"30 min","ingredients":["shrimp","tostada shells","black beans","lettuce","avocado","tomato","salsa verde","garlic","lime"],"steps":["Season and grill shrimp with garlic and salsa verde.","Spread tostada shells with refried black beans.","Top with shrimp, guacamole, shredded lettuce, and fresh toppings."],"sourceName":"Skinnytaste","sourceUrl":"https://www.skinnytaste.com/grilled-shrimp-tostadas/"},{"id":"mx-enchiladas-verdes","name":"Chicken Enchiladas Verdes","category":"Dinner","cuisine":"Mexican","time":"1 hr","ingredients":["chicken","white corn tortillas","salsa verde","queso fresco","onion","cilantro","lettuce","lime"],"steps":["Poach and shred chicken.","Fill warm corn tortillas and arrange in a baking dish with salsa verde.","Bake until hot and finish with queso fresco, onion, and cilantro."],"sourceName":"Skinnytaste","sourceUrl":"https://www.skinnytaste.com/enchiladas-verdes-green-enchiladas/"},{"id":"us-cheesy-chicken-rice","name":"Skillet Cheesy Chicken and Veggie Rice","category":"Dinner","cuisine":"American","time":"30 min","ingredients":["chicken","broccoli","cauliflower rice","onion","garlic","cheddar"],"steps":["Quick skillet of chicken, broccoli-cauliflower rice, garlic, and melted cheddar."],"sourceName":"Skinnytaste","sourceUrl":"https://www.skinnytaste.com/skillet-cheesy-chicken-and-veggie-rice/"},{"id":"us-chicken-divan","name":"Chicken Divan with Broccoli","category":"Dinner","cuisine":"American","time":"1 hr 15 min","ingredients":["chicken","broccoli","garlic","Greek yogurt","cheddar","breadcrumbs","chicken broth","lemon"],"steps":["Steam broccoli and prepare cooked chicken.","Stir together a creamy yogurt-based sauce and layer with chicken and broccoli.","Top with crumbs and cheese, then bake until golden and bubbling."],"sourceName":"Skinnytaste","sourceUrl":"https://www.skinnytaste.com/chicken-divan-lightened-up/"},{"id":"us-hamburger-helper","name":"Homemade Hamburger Helper","category":"Dinner","cuisine":"American","time":"40 min","ingredients":["ground beef","macaroni","cheddar","milk","beef broth","onion","garlic","tomato paste"],"steps":["Brown ground beef with onion and garlic.","Add macaroni, broth, milk, and seasonings; simmer until pasta is tender.","Stir in cheese until creamy."],"sourceName":"Skinnytaste","sourceUrl":"https://www.skinnytaste.com/homemade-hamburger-helper/"},{"id":"us-chicken-rice-casserole","name":"Chicken and Rice Casserole","category":"Dinner","cuisine":"American","time":"50 min","ingredients":["chicken","rice","broccoli","carrots","onion","chicken broth","milk","cheddar"],"steps":["Prepare a creamy from-scratch sauce with onion and broth.","Combine chicken, rice, and vegetables in a baking dish.","Bake until the rice is tender and the top is golden."],"sourceName":"Well Plated","sourceUrl":"https://www.wellplated.com/chicken-and-rice-casserole/"},{"id":"us-chicken-pot-pie-biscuits","name":"Chicken Pot Pie with Biscuits","category":"Dinner","cuisine":"American","time":"1 hr","ingredients":["chicken","mushrooms","carrots","peas","green beans","celery","onion","milk","biscuits"],"steps":["Cook chicken and vegetables in a creamy skillet filling.","Transfer to a baking dish and arrange biscuits over the top.","Bake until the filling bubbles and biscuits turn golden."],"sourceName":"Well Plated","sourceUrl":"https://www.wellplated.com/chicken-pot-pie-with-biscuits/"},{"id":"us-turkey-stuffed-zucchini","name":"Turkey Stuffed Zucchini Boats","category":"Dinner","cuisine":"American","time":"1 hr","ingredients":["zucchini","ground turkey","onion","shallot","garlic","parmesan","breadcrumbs","chicken broth"],"steps":["Halve zucchini and scoop out the centers.","Cook ground turkey with aromatics, Parmesan, and seasonings.","Fill zucchini, top with breadcrumbs, and bake until tender."],"sourceName":"Skinnytaste","sourceUrl":"https://www.skinnytaste.com/turkey-stuffed-zucchini-4-pts/"},{"id":"cn-chicken-broccoli","name":"Chinese Takeout Chicken and Broccoli","category":"Dinner","cuisine":"Chinese","time":"25 min","ingredients":["chicken","broccoli","garlic","ginger","oyster sauce","soy sauce","cornstarch","rice"],"steps":["Slice and briefly marinate chicken with soy and cornstarch.","Stir-fry chicken, then add broccoli, garlic, and ginger.","Toss with a glossy oyster-soy sauce and serve over rice."],"sourceName":"Omnivore's Cookbook","sourceUrl":"https://omnivorescookbook.com/chicken-and-broccoli/"},{"id":"cn-chicken-lo-mein","name":"Chicken Lo Mein","category":"Dinner","cuisine":"Chinese","time":"30 min","ingredients":["chicken","lo mein noodles","napa cabbage","bell pepper","snow peas","mushrooms","scallions","soy sauce","sesame oil"],"steps":["Cook noodles according to package directions.","Stir-fry chicken and vegetables over high heat.","Add noodles and savory sauce; toss until glossy."],"sourceName":"Omnivore's Cookbook","sourceUrl":"https://omnivorescookbook.com/chicken-lo-mein/"},{"id":"cn-beef-broccoli","name":"Beef and Broccoli","category":"Dinner","cuisine":"Chinese","time":"25 min","ingredients":["beef steak","broccoli","garlic","ginger","oyster sauce","soy sauce","cornstarch","rice"],"steps":["Thinly slice beef across the grain and toss with a little soy and cornstarch.","Sear beef in batches, then stir-fry broccoli.","Return beef to the pan with garlic-ginger brown sauce and serve with rice."],"sourceName":"Omnivore's Cookbook","sourceUrl":"https://omnivorescookbook.com/beef-and-broccoli/"},{"id":"cn-cashew-chicken","name":"Cashew Chicken","category":"Dinner","cuisine":"Chinese","time":"30 min","ingredients":["chicken thighs","cashews","bell pepper","onion","garlic","scallions","hoisin sauce","soy sauce"],"steps":["Brown bite-size chicken pieces in a hot skillet.","Add onion, pepper, and garlic and stir-fry until crisp-tender.","Toss with hoisin-soy sauce and toasted cashews."],"sourceName":"Once Upon a Chef","sourceUrl":"https://www.onceuponachef.com/recipes/cashew-chicken.html"},{"id":"cn-kung-pao","name":"Kung Pao Chicken","category":"Dinner","cuisine":"Chinese","time":"30 min","ingredients":["chicken","peanuts","green beans","red bell pepper","scallions","garlic","ginger","soy sauce","hoisin"],"steps":["Marinate chicken briefly with soy and cornstarch.","Stir-fry chicken with green beans, pepper, garlic, and ginger.","Add the savory-spicy sauce and peanuts; serve with rice."],"sourceName":"Once Upon a Chef","sourceUrl":"https://www.onceuponachef.com/recipes/kung-pao-chicken.html"},{"id":"cn-sesame-chicken","name":"Sesame Chicken","category":"Dinner","cuisine":"Chinese","time":"35 min","ingredients":["chicken","cornstarch","egg","soy sauce","rice vinegar","honey","garlic","ginger","sesame seeds","broccoli"],"steps":["Coat chicken pieces and pan-fry or air-fry until crisp and cooked through.","Simmer soy, honey, vinegar, garlic, and ginger into a sticky sauce.","Toss chicken in sauce, sprinkle with sesame seeds, and serve with broccoli and rice."],"sourceName":"CJ Eats Recipes","sourceUrl":"https://cjeatsrecipes.com/sesame-chicken/"},{"id":"cn-sweet-sour-chicken","name":"Sweet and Sour Chicken","category":"Dinner","cuisine":"Chinese","time":"35 min","ingredients":["chicken","bell pepper","pineapple","onion","rice vinegar","ketchup","soy sauce","cornstarch"],"steps":["Brown bite-size chicken pieces until cooked through.","Stir-fry peppers and onion, then add pineapple.","Toss with a tangy homemade sweet-and-sour sauce and serve over rice."],"sourceName":"Omnivore's Cookbook","sourceUrl":"https://omnivorescookbook.com/sweet-and-sour-chicken/"},{"id":"cn-shrimp-fried-rice","name":"Shrimp Fried Rice","category":"Dinner","cuisine":"Chinese","time":"20 min","ingredients":["shrimp","cooked rice","eggs","peas","carrots","scallions","garlic","soy sauce","sesame oil"],"steps":["Scramble eggs and set aside.","Stir-fry shrimp, carrots, and peas until shrimp are just cooked.","Add cold rice, scallions, soy, sesame oil, and eggs; toss over high heat."],"sourceName":"Two Plaid Aprons","sourceUrl":"https://twoplaidaprons.com/shrimp-fried-rice/"},{"id":"cn-pepper-steak","name":"Chinese Pepper Steak","category":"Dinner","cuisine":"Chinese","time":"25 min","ingredients":["beef steak","green bell pepper","red bell pepper","onion","garlic","ginger","soy sauce","oyster sauce"],"steps":["Sear thinly sliced beef quickly in a hot pan.","Stir-fry peppers and onion until crisp-tender.","Return beef with garlic, ginger, and savory sauce; serve over rice."],"sourceName":"CJ Eats Recipes","sourceUrl":"https://cjeatsrecipes.com/chinese-pepper-steak/"},{"id":"cn-orange-chicken","name":"Orange Chicken","category":"Dinner","cuisine":"Chinese","time":"35 min","ingredients":["chicken","orange juice","orange zest","soy sauce","rice vinegar","garlic","ginger","cornstarch","broccoli"],"steps":["Cook bite-size chicken pieces until golden and cooked through.","Reduce orange juice, zest, soy, vinegar, garlic, and ginger into a glossy sauce.","Toss chicken in sauce and serve with broccoli and rice."],"sourceName":"Omnivore's Cookbook","sourceUrl":"https://omnivorescookbook.com/orange-chicken/"},{"id":"cn-garlic-green-beans","name":"Chinese Garlic Green Beans","category":"Lunch","cuisine":"Chinese","time":"20 min","ingredients":["green beans","garlic","ginger","soy sauce","sesame oil","scallions","sesame seeds"],"steps":["Blister green beans in a hot skillet until browned and tender-crisp.","Add garlic, ginger, soy, and a splash of water.","Toss until glossy and finish with scallions and sesame seeds."],"sourceName":"Two Plaid Aprons","sourceUrl":"https://twoplaidaprons.com/chinese-garlic-green-beans/"},{"id":"us-bbq-chicken-flatbread","name":"BBQ Chicken Flatbreads","category":"Dinner","cuisine":"American","time":"20 min","ingredients":["rotisserie chicken","flatbread","barbecue sauce","red onion","mozzarella","cilantro"],"steps":["Heat oven to 425°F and place flatbreads on a baking sheet.","Toss shredded chicken with barbecue sauce and spread over the flatbreads.","Top with red onion and mozzarella; bake until crisp and melty, then finish with cilantro."],"sourceName":"My Life OS","sourceUrl":"https://www.foodnetwork.com/recipes"},{"id":"us-cheeseburger-sliders","name":"Cheeseburger Sliders","category":"Dinner","cuisine":"American","time":"30 min","ingredients":["ground beef","slider buns","cheddar","onion","pickles","lettuce","tomatoes"],"steps":["Season and cook small beef patties in a skillet.","Top each patty with cheddar so it melts.","Build sliders with lettuce, tomato, pickles, and your favorite burger sauce."],"sourceName":"My Life OS","sourceUrl":"https://www.foodnetwork.com/recipes"},{"id":"us-buffalo-chicken-wraps","name":"Buffalo Chicken Ranch Wraps","category":"Lunch","cuisine":"American","time":"15 min","ingredients":["rotisserie chicken","flour tortillas","buffalo sauce","ranch dressing","lettuce","cheddar"],"steps":["Toss warm shredded chicken with buffalo sauce.","Layer lettuce, chicken, cheddar, and ranch in tortillas.","Fold tightly and toast seam-side down until golden."],"sourceName":"My Life OS","sourceUrl":"https://www.foodnetwork.com/recipes"},{"id":"us-loaded-potato-dinner","name":"Loaded Baked Potato Bar","category":"Dinner","cuisine":"American","time":"55 min","ingredients":["potatoes","cheddar","sour cream","scallions","bacon","broccoli"],"steps":["Bake scrubbed potatoes at 425°F until fluffy inside.","Steam broccoli and cook bacon until crisp.","Split potatoes and load with cheddar, sour cream, broccoli, bacon, and scallions."],"sourceName":"My Life OS","sourceUrl":"https://www.foodnetwork.com/recipes"},{"id":"us-crispy-chicken-tenders","name":"Crispy Oven Chicken Tenders","category":"Dinner","cuisine":"American","time":"30 min","ingredients":["chicken","eggs","flour","breadcrumbs","parmesan","garlic powder"],"steps":["Cut chicken into strips and season.","Dip in flour, beaten egg, then breadcrumbs mixed with Parmesan and garlic powder.","Bake at 425°F, turning once, until crisp and cooked through."],"sourceName":"My Life OS","sourceUrl":"https://www.foodnetwork.com/recipes"},{"id":"us-sloppy-joes","name":"Classic Sloppy Joes","category":"Dinner","cuisine":"American","time":"25 min","ingredients":["ground beef","hamburger buns","onion","bell pepper","tomato sauce","tomato paste","garlic"],"steps":["Brown ground beef with diced onion and bell pepper; drain excess fat.","Stir in tomato sauce, tomato paste, garlic, and a little brown sugar and simmer until thick.","Spoon onto toasted buns and serve with a crunchy side."],"sourceName":"My Life OS","sourceUrl":"https://www.foodnetwork.com/recipes"},{"id":"us-chicken-parm-sandwich","name":"Chicken Parmesan Sandwiches","category":"Lunch","cuisine":"American","time":"25 min","ingredients":["chicken","hoagie rolls","marinara sauce","mozzarella","parmesan","breadcrumbs"],"steps":["Cook breaded chicken cutlets until golden and cooked through.","Spoon marinara over the cutlets and top with mozzarella and Parmesan.","Broil until bubbly and tuck into toasted hoagie rolls."],"sourceName":"My Life OS","sourceUrl":"https://www.foodnetwork.com/recipes"},{"id":"us-buffalo-chicken-potato","name":"Buffalo Chicken Stuffed Sweet Potatoes","category":"Dinner","cuisine":"American","time":"45 min","ingredients":["sweet potatoes","rotisserie chicken","buffalo sauce","Greek yogurt","scallions","cheddar"],"steps":["Bake sweet potatoes until soft.","Warm shredded chicken with buffalo sauce.","Split potatoes and fill with chicken, cheddar, Greek yogurt, and scallions."],"sourceName":"My Life OS","sourceUrl":"https://www.foodnetwork.com/recipes"},{"id":"us-breakfast-for-dinner","name":"Breakfast-for-Dinner Pancake Sandwiches","category":"Dinner","cuisine":"American","time":"25 min","ingredients":["pancake mix","eggs","cheddar","bacon","maple syrup"],"steps":["Cook small pancakes according to package directions.","Cook eggs and bacon; add cheddar to the eggs while warm.","Stack egg and bacon between pancakes and drizzle lightly with maple syrup."],"sourceName":"My Life OS","sourceUrl":"https://www.foodnetwork.com/recipes"},{"id":"us-philly-cheesesteak-quesadillas","name":"Philly Cheesesteak Quesadillas","category":"Dinner","cuisine":"American","time":"25 min","ingredients":["beef steak","flour tortillas","bell pepper","onion","provolone","mushrooms"],"steps":["Thinly slice beef and quickly sear in a hot skillet.","Cook peppers, onion, and mushrooms until tender; return beef to the pan.","Fill tortillas with the mixture and provolone, fold, and toast until crisp."],"sourceName":"My Life OS","sourceUrl":"https://www.foodnetwork.com/recipes"},{"id":"us-cobb-salad-wrap","name":"Cobb Salad Wraps","category":"Lunch","cuisine":"American","time":"15 min","ingredients":["flour tortillas","chicken","bacon","eggs","lettuce","tomatoes","cheddar","ranch dressing"],"steps":["Chop cooked chicken, bacon, hard-boiled eggs, lettuce, and tomatoes.","Toss lightly with ranch and cheddar.","Wrap in tortillas and slice in half."],"sourceName":"My Life OS","sourceUrl":"https://www.foodnetwork.com/recipes"},{"id":"us-mac-cheese-broccoli","name":"Creamy Broccoli Cheddar Mac","category":"Dinner","cuisine":"American","time":"25 min","ingredients":["macaroni","broccoli","milk","cheddar","butter","flour"],"steps":["Boil macaroni and add broccoli for the final few minutes; drain.","Make a quick butter-and-flour roux, whisk in milk, and stir until thick.","Melt in cheddar, fold in pasta and broccoli, and season to taste."],"sourceName":"My Life OS","sourceUrl":"https://www.foodnetwork.com/recipes"},{"id":"sn-mini-nachos","name":"Mini Loaded Nachos","category":"Snack","cuisine":"Mexican","time":"15 min","ingredients":["tortilla chips","black beans","cheddar","tomato","avocado","salsa"],"steps":["Arrange a layer of tortilla chips on a small sheet pan.","Add black beans, a sprinkle of cheddar, and diced tomato.","Bake until melted and top with avocado and salsa."],"sourceName":"My Life OS","sourceUrl":""},{"id":"sn-pita-pizza","name":"Mini Pita Pizzas","category":"Snack","cuisine":"Italian","time":"15 min","ingredients":["mini pita breads","pizza sauce","mozzarella","turkey pepperoni","bell pepper"],"steps":["Spread pizza sauce over mini pitas.","Add mozzarella, turkey pepperoni, and sliced bell pepper.","Bake until the cheese bubbles and pita edges crisp."],"sourceName":"My Life OS","sourceUrl":""},{"id":"sn-buffalo-chicken-cups","name":"Buffalo Chicken Lettuce Cups","category":"Snack","cuisine":"American","time":"10 min","ingredients":["rotisserie chicken","buffalo sauce","ranch dressing","romaine leaves","cheddar"],"steps":["Toss shredded chicken with buffalo sauce.","Spoon into crisp romaine leaves.","Finish with a little ranch and shredded cheddar."],"sourceName":"My Life OS","sourceUrl":""},{"id":"sn-pizza-quesadilla","name":"Pizza Quesadilla","category":"Snack","cuisine":"Italian","time":"10 min","ingredients":["flour tortilla","mozzarella","turkey pepperoni","pizza sauce","Italian seasoning"],"steps":["Layer mozzarella and turkey pepperoni over half a tortilla.","Fold and toast in a lightly buttered skillet until crisp and melty.","Cut into wedges and dip in warm pizza sauce."],"sourceName":"My Life OS","sourceUrl":""},{"id":"sn-parmesan-fries","name":"Garlic Parmesan Fries","category":"Snack","cuisine":"American","time":"25 min","ingredients":["frozen potato fries","olive oil","parmesan","garlic","parsley"],"steps":["Bake or air-fry fries until golden and crisp.","Toss with a little olive oil, minced garlic, and Parmesan.","Finish with parsley and serve with ketchup or ranch."],"sourceName":"My Life OS","sourceUrl":""},{"id":"sn-pretzel-hummus","name":"Pretzel Bites with Honey Mustard Yogurt Dip","category":"Snack","cuisine":"American","time":"15 min","ingredients":["soft pretzel bites","Greek yogurt","honey","Dijon mustard"],"steps":["Warm soft pretzel bites according to package directions.","Stir Greek yogurt with honey and Dijon mustard.","Serve pretzels warm with the creamy sweet-and-tangy dip."],"sourceName":"My Life OS","sourceUrl":""},{"id":"sn-spinach-dip","name":"Creamy Spinach Dip with Pita Chips","category":"Snack","cuisine":"American","time":"15 min","ingredients":["spinach","Greek yogurt","cream cheese","parmesan","garlic","pita chips"],"steps":["Chop spinach and mix with Greek yogurt, a little cream cheese, Parmesan, and garlic.","Chill briefly so the flavors come together.","Serve with pita chips and crunchy vegetables."],"sourceName":"My Life OS","sourceUrl":""},{"id":"sn-turkey-sliders","name":"Turkey Cheeseburger Sliders","category":"Snack","cuisine":"American","time":"20 min","ingredients":["ground turkey","slider buns","cheddar","lettuce","tomato","pickles"],"steps":["Season ground turkey and shape into small patties.","Cook in a skillet until fully cooked and add cheddar to melt.","Serve on slider buns with lettuce, tomato, and pickles."],"sourceName":"My Life OS","sourceUrl":""},{"id":"sn-chocolate-yogurt","name":"Chocolate Strawberry Yogurt Bowl","category":"Snack","cuisine":"American","time":"5 min","ingredients":["vanilla Greek yogurt","strawberries","dark chocolate chips","granola"],"steps":["Spoon vanilla Greek yogurt into a bowl.","Top with sliced strawberries and a little granola.","Sprinkle with dark chocolate chips."],"sourceName":"My Life OS","sourceUrl":""},{"id":"sn-cinnamon-apple","name":"Warm Cinnamon Apples with Vanilla Yogurt","category":"Snack","cuisine":"American","time":"10 min","ingredients":["apple","butter","cinnamon","brown sugar","vanilla Greek yogurt"],"steps":["Slice apple and sauté in a little butter until tender.","Add cinnamon and a sprinkle of brown sugar.","Serve warm over vanilla Greek yogurt."],"sourceName":"My Life OS","sourceUrl":""},{"id":"sn-chocolate-banana","name":"Chocolate-Dipped Banana Bites","category":"Snack","cuisine":"American","time":"15 min","ingredients":["bananas","dark chocolate chips","peanut butter","chopped peanuts"],"steps":["Slice bananas into bite-size rounds.","Add a tiny dab of peanut butter between pairs of slices.","Dip halfway in melted chocolate, sprinkle with peanuts, and chill until set."],"sourceName":"My Life OS","sourceUrl":""},{"id":"sn-chicken-quesadilla","name":"Chicken & Cheese Quesadilla Wedges","category":"Snack","cuisine":"Mexican","time":"15 min","ingredients":["flour tortilla","rotisserie chicken","cheddar","black beans","salsa","sour cream"],"steps":["Add chicken, black beans, and cheddar to half a tortilla.","Fold and toast in a skillet until golden and cheese melts.","Slice into wedges and serve with salsa and a little sour cream."],"sourceName":"My Life OS","sourceUrl":""},{"id":"sn-sweet-salty-popcorn","name":"Sweet & Salty Popcorn Mix","category":"Snack","cuisine":"American","time":"8 min","ingredients":["popcorn","pretzels","dark chocolate chips","dried cranberries","light butter"],"steps":["Pop popcorn and toss with pretzel pieces and dried cranberries.","Drizzle lightly with melted butter.","Add a small handful of dark chocolate chips while still warm."],"sourceName":"My Life OS","sourceUrl":""},{"id":"sn-crab-cucumber","name":"Crab & Cucumber Sushi Cups","category":"Snack","cuisine":"Chinese","time":"15 min","ingredients":["imitation crab","cucumber","cooked sushi rice","light mayonnaise","soy sauce","sesame seeds"],"steps":["Mix chopped imitation crab with a little mayonnaise and soy sauce.","Spoon over small portions of seasoned sushi rice.","Top with cucumber and sesame seeds."],"sourceName":"My Life OS","sourceUrl":""},{"id":"sn-sesame-chicken-bites","name":"Sticky Sesame Chicken Bites","category":"Snack","cuisine":"Chinese","time":"25 min","ingredients":["chicken breast","cornstarch","soy sauce","honey","garlic","sesame seeds"],"steps":["Cut chicken into bite-size pieces and lightly coat with cornstarch.","Pan-cook until golden and fully cooked.","Toss with a quick honey-soy-garlic glaze and sprinkle with sesame seeds."],"sourceName":"My Life OS","sourceUrl":""},{"id":"us-parmesan-chicken-cutlets","name":"Crispy Parmesan Chicken Cutlets","category":"Dinner","cuisine":"American","time":"20 min","ingredients":["boneless skinless chicken breasts","all-purpose flour","eggs","Dijon mustard","panko breadcrumbs","grated Parmesan","Italian seasoning","garlic powder","olive oil","lemon","salt","black pepper"],"steps":["Slice chicken breasts horizontally into thin cutlets and pound to an even thickness. Pat dry and season with salt and pepper.","Set out three shallow bowls: flour; beaten eggs with Dijon; and panko mixed with Parmesan, Italian seasoning, and garlic powder.","Dredge each cutlet in flour, egg, then Parmesan-panko, pressing the coating on.","Heat olive oil in a large skillet over medium-high heat. Cook cutlets in a single layer for about 4–5 minutes per side, until golden and the center reaches 165°F. Cook in batches if needed.","Finish with flaky salt and serve with lemon wedges."],"sourceName":"Platings and Pairings","sourceUrl":"https://www.platingsandpairings.com/parmesan-chicken-cutlets/"},{"id":"us-garlic-butter-steak-bites","name":"Garlic Butter Steak Bites","category":"Dinner","cuisine":"American","time":"15 min","ingredients":["sirloin steak","olive oil","butter","garlic","fresh parsley","salt","black pepper"],"steps":["Pat steak dry and cut into bite-size cubes. Season with salt and pepper.","Heat olive oil in a large skillet over high heat. Sear steak in a single layer for about 2 minutes without moving, then stir and cook another 2–3 minutes. Work in batches if needed.","Transfer steak to a plate. Reduce heat to medium and melt butter in the same skillet.","Add minced garlic and parsley; stir for about 1 minute until fragrant.","Return steak to the skillet and toss to coat in garlic butter. Serve immediately."],"sourceName":"GypsyPlate","sourceUrl":"https://gypsyplate.com/garlic-butter-steak-bites/"},{"id":"us-garlic-butter-steak-potatoes","name":"Garlic Butter Steak and Potatoes","category":"Dinner","cuisine":"American","time":"20 min","ingredients":["sirloin steak","Yukon Gold potatoes","olive oil","butter","garlic","dried rosemary","dried oregano","salt","black pepper","fresh parsley"],"steps":["Dice potatoes into small ½-inch cubes so they cook quickly. Cut steak into bite-size pieces and season with salt and pepper.","Heat olive oil and half the butter in a large skillet over medium-high heat. Add potatoes, garlic, rosemary, oregano, salt, and pepper. Cook about 7–8 minutes, stirring occasionally, until fork-tender and browned; remove to a plate.","Add remaining butter and raise heat. Sear steak in a single layer for about 1–3 minutes, turning once, until browned and cooked to your preferred doneness.","Return potatoes to the skillet and toss everything together. Finish with chopped parsley and serve."],"sourceName":"The Cookie Rookie","sourceUrl":"https://www.thecookierookie.com/garlic-butter-steak-and-potatoes/"},{"id":"us-chicken-scampi-pasta","name":"Chicken Scampi Pasta","category":"Dinner","cuisine":"American","time":"25 min","ingredients":["thin-sliced chicken cutlets","angel hair pasta","olive oil","unsalted butter","garlic","crushed red pepper flakes","dry white wine or chicken broth","lemon zest","lemon juice","fresh parsley","salt","black pepper","grated Parmesan"],"steps":["Bring salted water to a boil and cook angel hair according to package directions; reserve a little pasta water and drain.","Season chicken strips with salt and pepper. Heat olive oil in a large skillet and cook chicken until golden and cooked through; transfer to a plate.","Melt butter in the skillet. Add sliced garlic and red pepper flakes and cook briefly until fragrant.","Pour in white wine or chicken broth and simmer for a few minutes. Stir in lemon zest and juice.","Add drained pasta and chicken. Toss with parsley and a splash of reserved pasta water until glossy. Finish with Parmesan."],"sourceName":"Food Network","sourceUrl":"https://www.foodnetwork.com/recipes/food-network-kitchen/chicken-scampi-pasta-5588113"},{"id":"mx-copycat-crunchwrap","name":"Copycat Crunchwrap Supreme","category":"Dinner","cuisine":"Mexican","time":"25 min","ingredients":["ground beef","large flour tortillas","taco seasoning","water","nacho cheese sauce","crunchy tostada shells","sour cream","shredded lettuce","diced tomatoes","shredded Mexican cheese","neutral oil"],"steps":["Brown ground beef in a skillet, drain excess fat, then stir in taco seasoning and water. Simmer until thickened.","Warm the flour tortillas so they fold easily. Place seasoned beef in the center, followed by nacho cheese and a tostada shell.","Spread sour cream over the tostada, then add lettuce, tomatoes, and shredded cheese.","Fold the tortilla edges up and over the filling, working around the circle to make a sealed hexagon.","Place seam-side down in a lightly oiled skillet over medium heat. Cook 1–2 minutes per side until golden and crisp. Serve warm."],"sourceName":"Kroll's Korner","sourceUrl":"https://krollskorner.com/recipes/homemade-crunchwrap-supreme/"},{"id":"us-southwestern-turkey-burgers","name":"Southwestern Turkey Burgers","category":"Dinner","cuisine":"American","time":"25 min","ingredients":["ground turkey","red onion","fresh cilantro","jalapeño","ground cumin","salt","avocado","lime","whole wheat burger buns","lettuce","tomato"],"steps":["Mash avocado with fresh lime juice in a small bowl to make a quick guacamole. Set aside.","Combine ground turkey, finely chopped red onion, cilantro, minced jalapeño, cumin, and salt. Mix gently and shape into four patties.","Heat a lightly oiled nonstick skillet over medium heat. Cook patties about 4–6 minutes per side, until the centers reach 165°F.","Serve on buns with guacamole, lettuce, tomato, and favorite burger toppings."],"sourceName":"Snacking in Sneakers","sourceUrl":"https://www.snackinginsneakers.com/southwestern-turkey-burgers-guacamole/"},{"id":"drink-strawberry-pineapple-mojito","name":"Strawberry Pineapple Mojito Mocktail","category":"Drink","cuisine":"Mocktail","time":"10 min","ingredients":["fresh strawberries","diced pineapple","fresh mint leaves","fresh lime juice","pineapple juice","simple syrup","lemon-lime soda","ice"],"steps":["Add strawberries, diced pineapple, mint leaves, and lime juice to a tall glass. Muddle until the fruit is crushed and the mint is fragrant.","Stir in pineapple juice and simple syrup.","Fill the glass with ice and top with lemon-lime soda. Stir gently to combine.","Garnish with mint and a strawberry or pineapple wedge. Serve immediately. No alcohol."],"sourceName":"Healthy Little Peach","sourceUrl":"https://healthylittlepeach.com/strawberry-pineapple-mojito-mocktail/"},{"id":"drink-virgin-pina-colada","name":"Virgin Piña Colada","category":"Drink","cuisine":"Mocktail","time":"5 min","ingredients":["pineapple juice","cream of coconut","ice","vanilla extract","pineapple wedges","maraschino cherries"],"steps":["Add pineapple juice, cream of coconut, ice, and vanilla extract to a blender.","Blend until smooth and creamy.","Pour into chilled glasses and garnish with pineapple and a maraschino cherry. Serve immediately. No alcohol."],"sourceName":"Mocktail.net","sourceUrl":"https://mocktail.net/virgin-pina-colada-recipe/"},{"id":"drink-sparkling-pineapple-strawberry","name":"Sparkling Pineapple Strawberry Mocktail","category":"Drink","cuisine":"Mocktail","time":"10 min","ingredients":["fresh strawberries","pineapple chunks","water","fresh mint","sparkling water","ice","sweetener optional"],"steps":["Blend strawberries, pineapple chunks, water, and mint until smooth.","Fill two glasses with ice and divide the fruit mixture between them.","Top each glass with sparkling water and stir gently.","Taste and add a little sweetener if desired. Garnish with mint and serve. No alcohol."],"sourceName":"Food Sharing Vegan","sourceUrl":"https://foodsharingvegan.com/sparkling-pineapple-strawberry-mocktail/"},{"id":"drink-peach-pineapple-mojito","name":"Peach Pineapple Mojito Mocktail","category":"Drink","cuisine":"Mocktail","time":"10 min","ingredients":["fresh diced peaches","fresh mint leaves","lime juice","coconut-pineapple sparkling water","pineapple juice","ice"],"steps":["Add diced peaches, mint leaves, and lime juice to a glass or small bowl.","Muddle until the peaches soften and the mint becomes fragrant.","Transfer to a tall glass, add ice, then pour in coconut-pineapple sparkling water and pineapple juice.","Stir gently and serve with a peach slice and mint sprig. No alcohol."],"sourceName":"Brooklyn Active Mama","sourceUrl":"https://brooklynactivemama.com/peach-pineapple-mojito-mocktail/"}]"#.utf8))) ?? []
}
private enum RecipeStyle {
 static var ink: Color { LifePalette.canvas }
 static let panel=Color(red:0.105,green:0.087,blue:0.086)
 static let raised=Color(red:0.145,green:0.116,blue:0.112)
 static let bronze=Color(red:0.73,green:0.56,blue:0.37)
 static let rose=Color(red:0.72,green:0.43,blue:0.48)
 static let cream=Color(red:0.94,green:0.89,blue:0.82)
 static let muted=Color(red:0.66,green:0.61,blue:0.57)
}

struct NativeRecipesView: View {
 var onOpenGroceries: () -> Void = {}
 @AppStorage("my-life-os.native.recipes.saved.v1") private var savedJSON="[]"
 @AppStorage("my-life-os.native.recipes.meals.v1") private var mealsJSON="[]"
 @AppStorage("native.groceries.list.v1") private var groceriesJSON="[]"
 @AppStorage("native.kroger.pendingIngredientBatch.v1") private var pendingKrogerIngredientsJSON="[]"
 @State private var search=""
 @State private var cuisine="All"
 @State private var category="All"
 @State private var savedOnly=false
 @State private var selected:NativeRecipe?
 @State private var planner=false
 @State private var groceries=false
 @State private var date=Date()
 @State private var slot="Dinner"

 private var saved:Set<String>{Set((try? JSONDecoder().decode([String].self,from:Data(savedJSON.utf8))) ?? [])}
 private var meals:[PlannedRecipe]{(try? JSONDecoder().decode([PlannedRecipe].self,from:Data(mealsJSON.utf8))) ?? []}
 private var ingredients:[NativeGroceryItem]{(try? JSONDecoder().decode([NativeGroceryItem].self,from:Data(groceriesJSON.utf8))) ?? []}
 private var results:[NativeRecipe]{RecipeData.all.filter{r in
  (cuisine=="All" || r.cuisine==cuisine) && (category=="All" || r.category==category) &&
  (!savedOnly || saved.contains(r.id)) &&
  (search.isEmpty || r.name.localizedCaseInsensitiveContains(search) || r.ingredients.contains{$0.localizedCaseInsensitiveContains(search)})
 }}

 var body:some View{
  ScrollView{
   VStack(alignment:.leading,spacing:20){
    VStack(alignment:.leading,spacing:8){
     Text("MY LIFE OS  /  KITCHEN").font(.caption.weight(.semibold)).tracking(2).foregroundStyle(RecipeStyle.bronze)
     Text("The Recipe Edit").font(.system(size:38,design:.serif)).foregroundStyle(RecipeStyle.cream)
     Text("Everyday favorites, easy weeknight dinners and fresh inspiration.").font(.title3).foregroundStyle(RecipeStyle.muted)
    }
    HStack(spacing:10){metric("RECIPES","\(RecipeData.all.count)");metric("SAVED","\(saved.count)");metric("MEALS PLANNED","\(meals.count)")}
    HStack { Image(systemName: "magnifyingglass").foregroundStyle(RecipeStyle.bronze); TextField("Search recipes or ingredients", text: $search).tint(RecipeStyle.bronze); if !search.isEmpty { Button { search = "" } label: { Image(systemName: "xmark.circle.fill") } } }
     .padding(14).background(RecipeStyle.panel,in:RoundedRectangle(cornerRadius:13))
    ScrollView(.horizontal,showsIndicators:false){HStack{ForEach(["All","Italian","Mexican","American","Chinese","Mocktail"],id:\.self){v in chip(v == "Mocktail" ? "Mocktails" : v,active:cuisine==v){cuisine=v}}}}
    HStack{ForEach(["All","Breakfast","Lunch","Dinner","Snack","Drink"],id:\.self){v in chip(v == "Drink" ? "Drinks" : v,active:category==v){category=v}}}
    HStack{Text(savedOnly ? "SAVED RECIPES":"THE COLLECTION").font(.caption.weight(.semibold)).tracking(1.5).foregroundStyle(RecipeStyle.bronze);Spacer();Button(savedOnly ? "Show all":"Saved only"){savedOnly.toggle()}.foregroundStyle(RecipeStyle.rose)}
    if results.isEmpty {
     VStack(spacing: 10) {
      Image(systemName: "magnifyingglass")
       .font(.system(size: 28))
       .foregroundStyle(RecipeStyle.bronze)
      Text("No recipes found")
       .font(.system(size: 20, design: .serif))
       .foregroundStyle(RecipeStyle.cream)
      Text("Try another search or filter.")
       .font(.subheadline)
       .foregroundStyle(RecipeStyle.muted)
     }
     .frame(maxWidth: .infinity)
     .padding(32)
    }
    else{LazyVGrid(columns:[GridItem(.flexible(),spacing:12),GridItem(.flexible(),spacing:12)],spacing:12){ForEach(results) { r in
     FlippingRecipeCard(recipe: r, isSaved: saved.contains(r.id)) { selected = r }
      .accessibilityIdentifier("recipes.card.\(r.id)")
    }}}
    VStack(alignment:.leading,spacing:12){
     HStack{Text("WEEKLY MEAL PLAN").font(.caption.weight(.semibold)).tracking(1.4).foregroundStyle(RecipeStyle.bronze);Spacer();Button("Open planner"){planner=true}.foregroundStyle(RecipeStyle.rose)}
     if meals.isEmpty{Text("Your plan starts here. Add a recipe to a day.").foregroundStyle(RecipeStyle.muted)}
     ForEach(meals){m in HStack{Text(m.slot.uppercased()).font(.caption2.weight(.bold)).foregroundStyle(RecipeStyle.bronze).frame(width:75,alignment:.leading);VStack(alignment:.leading){Text(m.name).foregroundStyle(RecipeStyle.cream);Text(m.date).font(.caption2).foregroundStyle(RecipeStyle.muted)};Spacer();Button{removeMeal(m)}label:{Image(systemName:"trash").foregroundStyle(RecipeStyle.muted)}}}
     HStack{Button("Plan a meal"){planner=true};Spacer();Button("Grocery list (\(ingredients.count))"){groceries=true}}
    }.padding(18).background(RecipeStyle.panel,in:RoundedRectangle(cornerRadius:16))
    Label("Saved locally on this iPad · cloud writes disabled",systemImage:"lock.shield").font(.caption).foregroundStyle(RecipeStyle.muted)
   }.padding(24).frame(maxWidth:1100,alignment:.leading).frame(maxWidth:.infinity,alignment:.topLeading)
  }.background(RecipeStyle.ink).navigationTitle("Recipes")
  .sheet(item:$selected){r in detail(r).presentationDetents([.large])}
  .sheet(isPresented:$planner){mealPlanner.presentationDetents([.medium,.large])}
  .sheet(isPresented:$groceries){grocerySheet.presentationDetents([.medium,.large])}
 }

 private func metric(_ title:String,_ value:String)->some View{VStack(alignment:.leading,spacing:6){Text(value).font(.system(size:24,design:.serif)).foregroundStyle(RecipeStyle.cream);Text(title).font(.system(size:9,weight:.semibold)).tracking(1).foregroundStyle(RecipeStyle.muted)}.frame(maxWidth:.infinity,minHeight:68,alignment:.leading).padding(12).background(RecipeStyle.panel,in:RoundedRectangle(cornerRadius:12))}
 private func chip(_ value:String,active:Bool,action:@escaping()->Void)->some View{Button(action:action){Text(value).font(.caption.weight(.semibold)).foregroundStyle(active ? RecipeStyle.ink:RecipeStyle.cream).padding(.horizontal,12).padding(.vertical,9).background(active ? RecipeStyle.bronze:RecipeStyle.panel,in:Capsule())}.buttonStyle(.plain)}

 private func detail(_ r:NativeRecipe)->some View{NavigationStack{ScrollView{VStack(alignment:.leading,spacing:17){
  RecipeSourceImage(sourceURL: r.sourceUrl, height: 300)
  Text("\(r.cuisine.uppercased())  /  \(r.category.uppercased())").font(.caption.weight(.semibold)).tracking(1.4).foregroundStyle(RecipeStyle.bronze)
  Text(r.name).font(.system(size:34,design:.serif)).foregroundStyle(RecipeStyle.cream)
  HStack{Label(r.time,systemImage:"clock");Label("\(r.ingredients.count) ingredients",systemImage:"basket")}.font(.subheadline).foregroundStyle(RecipeStyle.muted)
  HStack{Button{toggleSaved(r)}label:{Label(saved.contains(r.id) ? "Saved":"Save recipe",systemImage:saved.contains(r.id) ? "heart.fill":"heart")}.buttonStyle(.borderedProminent).tint(RecipeStyle.rose)
   Button{addIngredients(r);selected=nil;onOpenGroceries()}label:{Label("Add ingredients",systemImage:"basket.badge.plus")}.buttonStyle(.bordered).tint(RecipeStyle.bronze)}
  if r.category != "Drink" { Button{addMeal(r);selected=nil}label:{Label("Add to meal plan",systemImage:"calendar.badge.plus")}.buttonStyle(.bordered).tint(RecipeStyle.bronze) }
  section("INGREDIENTS")
  ForEach(r.ingredients,id:\.self){Text("•  \($0.capitalized)").foregroundStyle(RecipeStyle.cream)}
  section("METHOD")
  ForEach(Array(r.steps.enumerated()),id:\.offset){i,step in HStack(alignment:.top,spacing:12){Text(String(format:"%02d",i+1)).foregroundStyle(RecipeStyle.bronze).font(.caption.monospacedDigit());Text(step).foregroundStyle(RecipeStyle.cream)}}
  if !r.sourceUrl.isEmpty,let url=URL(string:r.sourceUrl){Link("View original recipe · \(r.sourceName)",destination:url).foregroundStyle(RecipeStyle.rose).font(.caption)}
  else{Text("Recipe from My Life OS").font(.caption).foregroundStyle(RecipeStyle.muted)}
 }.padding(24)}.background(RecipeStyle.ink).navigationTitle("Recipe").toolbar{ToolbarItem(placement:.confirmationAction){Button("Done"){selected=nil}.foregroundStyle(RecipeStyle.bronze)}}}.preferredColorScheme(.dark)}
 private func section(_ t:String)->some View{Text(t).font(.caption.weight(.bold)).tracking(1.5).foregroundStyle(RecipeStyle.bronze).padding(.top,8)}
 private func toggleSaved(_ r:NativeRecipe){var v=saved;if v.contains(r.id){v.remove(r.id)}else{v.insert(r.id)};savedJSON=encode(Array(v).sorted())}
 private func addIngredients(_ recipe: NativeRecipe) {
  var updated = ingredients
  for ingredient in recipe.ingredients {
   let alreadyAdded = updated.contains {
    $0.name.localizedCaseInsensitiveCompare(ingredient) == .orderedSame
   }
   if !alreadyAdded {
    updated.append(NativeGroceryItem(name: ingredient))
   }
  }
  groceriesJSON = encode(updated)
  pendingKrogerIngredientsJSON = encode(recipe.ingredients)
 }
 private func addMeal(_ r:NativeRecipe){let f=DateFormatter();f.dateFormat="yyyy-MM-dd";let day=f.string(from:date);var v=meals;v.removeAll{$0.date==day && $0.slot==slot};v.append(PlannedRecipe(recipeID:r.id,name:r.name,date:day,slot:slot));mealsJSON=encode(v)}
 private func removeMeal(_ m:PlannedRecipe){mealsJSON=encode(meals.filter{$0.id != m.id})}
 private func encode<T:Encodable>(_ v:T)->String{String(data:(try? JSONEncoder().encode(v)) ?? Data("[]".utf8),encoding:.utf8) ?? "[]"}
 private var mealPlanner: some View {
  NavigationStack {
   Form {
    Section("Choose a meal") {
     DatePicker("Date", selection: $date, displayedComponents: .date)
     Picker("Meal", selection: $slot) {
      ForEach(["Breakfast", "Lunch", "Dinner", "Snack"], id: \.self) { meal in
       Text(meal)
      }
     }
    }
    Section("Add from the collection") {
     ForEach(RecipeData.all) { recipe in
      Button {
       addMeal(recipe)
       planner = false
      } label: {
       VStack(alignment: .leading) {
        Text(recipe.name)
        Text("\(recipe.cuisine) · \(recipe.time)")
         .font(.caption)
         .foregroundStyle(.secondary)
       }
      }
     }
    }
    Section("Planned meals") {
     ForEach(meals) { meal in
      HStack {
       Text("\(meal.date) · \(meal.slot)")
       Spacer()
       Text(meal.name).lineLimit(1)
      }
     }
    }
   }
   .navigationTitle("Weekly Meal Plan")
   .toolbar {
    ToolbarItem(placement: .confirmationAction) {
     Button("Done") { planner = false }
    }
   }
  }
 }
 private var grocerySheet:some View{NavigationStack{List{ForEach(ingredients){Text($0.name.capitalized)}.onDelete{offsets in var v=ingredients;v.remove(atOffsets:offsets);groceriesJSON=encode(v)}}.navigationTitle("Recipe Grocery List").toolbar{ToolbarItem(placement:.confirmationAction){Button("Done"){groceries=false}}}}}
}


/// Weekly planner card shared with the Recipes collection. Uses the same
/// persisted meal and grocery records so changes stay visible in both tabs.
struct NativeWeeklyMealPlannerView: View {
 @AppStorage("my-life-os.native.recipes.meals.v1") private var mealsJSON = "[]"
 @AppStorage("native.groceries.list.v1") private var groceriesJSON = "[]"
 @AppStorage("native.kroger.pendingIngredientBatch.v1") private var pendingKrogerIngredientsJSON = "[]"

 @State private var weekAnchor = Calendar.current.startOfDay(for: .now)
 @State private var selectedDate = Calendar.current.startOfDay(for: .now)
 @State private var selectedSlot = "Dinner"
 @State private var selectedRecipeID = ""
 @State private var showingRecipePicker = false

 private let calendar = Calendar.current
 private let slots = ["Breakfast", "Lunch", "Dinner", "Snack"]
 private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
 private var meals: [PlannedRecipe] {
  (try? JSONDecoder().decode([PlannedRecipe].self, from: Data(mealsJSON.utf8))) ?? []
 }
 private var weekStart: Date {
  let weekday = calendar.component(.weekday, from: weekAnchor)
  let offset = (weekday - calendar.firstWeekday + 7) % 7
  return calendar.date(byAdding: .day, value: -offset, to: weekAnchor) ?? weekAnchor
 }
 private var weekDays: [Date] {
  (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: weekStart) }
 }
 private func stamp(_ date: Date) -> String {
  let f = DateFormatter()
  f.locale = Locale(identifier: "en_US_POSIX")
  f.calendar = calendar
  f.timeZone = calendar.timeZone
  f.dateFormat = "yyyy-MM-dd"
  return f.string(from: date)
 }
 private func planned(_ date: Date, _ slot: String) -> PlannedRecipe? {
  meals.first { $0.date == stamp(date) && $0.slot == slot }
 }
 private var weekMeals: [PlannedRecipe] {
  let dates = Set(weekDays.map(stamp))
  return meals.filter { dates.contains($0.date) }
 }
 private var selectedRecipe: NativeRecipe? {
  RecipeData.all.first { $0.id == selectedRecipeID && $0.category.caseInsensitiveCompare(selectedSlot) == .orderedSame }
 }
 var body: some View {
  VStack(alignment: .leading, spacing: 16) {
   HStack(alignment: .firstTextBaseline) {
    Text("This week’s meals")
     .font(.system(size: 25, weight: .semibold, design: .serif))
     .foregroundStyle(LifePalette.cream)
    Spacer()
    Text("\(weekMeals.count) planned")
     .font(.subheadline.weight(.medium))
     .foregroundStyle(LifePalette.muted)
   }
   VStack(alignment: .leading, spacing: 10) {
    Text("CHOOSE A DATE IN YOUR WEEK")
     .font(.caption.weight(.semibold)).tracking(1.2).foregroundStyle(LifePalette.muted)
    DatePicker("Selected date", selection: $selectedDate, displayedComponents: .date)
     .datePickerStyle(.compact)
     .tint(LifePalette.bronze)
     .onChange(of: selectedDate) { value in
      if !weekDays.contains(where: { calendar.isDate($0, inSameDayAs: value) }) {
       weekAnchor = value
      }
     }
    ScrollView(.horizontal, showsIndicators: false) {
     HStack(spacing: 7) {
      ForEach(weekDays, id: \.self) { day in
       let active = calendar.isDate(day, inSameDayAs: selectedDate)
       Button { selectedDate = day } label: {
        VStack(spacing: 3) {
         Text(day.formatted(.dateTime.weekday(.abbreviated)))
          .font(.caption2.weight(.medium))
         Text(day.formatted(.dateTime.month(.abbreviated).day()))
          .font(.caption.weight(.semibold))
        }
        .foregroundStyle(active ? LifePalette.ink : LifePalette.cream)
        .padding(.horizontal, 12).padding(.vertical, 9)
        .background(active ? LifePalette.bronze : LifePalette.panelRaised, in: Capsule())
       }.buttonStyle(.plain)
      }
     }
    }
    HStack(spacing: 7) {
     ForEach(slots, id: \.self) { slot in
      let active = selectedSlot == slot
      Button { selectedSlot = slot; selectedRecipeID = "" } label: {
       Text(slot)
        .font(.caption.weight(.semibold))
        .foregroundStyle(active ? LifePalette.ink : LifePalette.cream)
        .padding(.horizontal, 13).padding(.vertical, 8)
        .background(active ? LifePalette.bronze : LifePalette.panelRaised, in: Capsule())
      }.buttonStyle(.plain)
     }
    }
   }
   VStack(alignment: .leading, spacing: 10) {
    Text("CHOOSE A RECIPE")
     .font(.caption.weight(.semibold)).tracking(1.2).foregroundStyle(LifePalette.muted)
    Picker("Select a recipe", selection: $selectedRecipeID) {
     Text("Select a recipe…").tag("")
     ForEach(RecipeData.all.filter { $0.category.caseInsensitiveCompare(selectedSlot) == .orderedSame }) { recipe in
      Text(recipe.name).tag(recipe.id)
     }
    }
    .pickerStyle(.menu)
    .tint(LifePalette.cream)
    .padding(.horizontal, 12).padding(.vertical, 5)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(LifePalette.panelRaised, in: RoundedRectangle(cornerRadius: 10))
    Button(action: addSelectedRecipe) {
     Label("Add to this week", systemImage: "calendar.badge.plus")
      .font(.subheadline.weight(.semibold))
      .foregroundStyle(LifePalette.ink)
      .padding(.horizontal, 17).padding(.vertical, 12)
      .background(LifePalette.bronze, in: RoundedRectangle(cornerRadius: 11))
    }
    .buttonStyle(.plain)
    .disabled(selectedRecipe == nil)
    .opacity(selectedRecipe == nil ? 0.55 : 1)
   }
   Text("Each day can include breakfast, lunch, dinner, and snacks. Your recipe dropdown uses the same listings as your Recipes library.")
    .font(.caption).foregroundStyle(LifePalette.muted)
   LazyVGrid(columns: columns, spacing: 12) {
    ForEach(weekDays, id: \.self) { day in
     dayMealCard(day)
    }
   }
   Button(action: addWeekGroceries) {
    Label("Send ingredients to Groceries", systemImage: "basket")
     .font(.subheadline.weight(.semibold))
     .foregroundStyle(LifePalette.cream)
     .frame(maxWidth: .infinity).padding(12)
     .background(LifePalette.panelRaised, in: RoundedRectangle(cornerRadius: 10))
   }
   .buttonStyle(.plain)
  }
  .padding(20).background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 18))
  .accessibilityIdentifier("planner.weeklyMeals")
 }
 private func dayMealCard(_ day: Date) -> some View {
  VStack(alignment: .leading, spacing: 12) {
   HStack {
    Text(day.formatted(.dateTime.weekday(.abbreviated)).uppercased())
     .font(.caption.weight(.semibold)).tracking(1.1).foregroundStyle(LifePalette.muted)
    Spacer()
    Text(day.formatted(.dateTime.month(.abbreviated).day()).uppercased())
     .font(.caption2.weight(.medium)).foregroundStyle(LifePalette.muted)
   }
   ForEach(slots, id: \.self) { slot in
    VStack(alignment: .leading, spacing: 4) {
     if let meal = planned(day, slot) {
      HStack(alignment: .firstTextBaseline, spacing: 3) {
       Text("\(slot):").font(.caption.weight(.semibold)).foregroundStyle(LifePalette.cream)
       Text(meal.name).font(.caption).foregroundStyle(LifePalette.muted).fixedSize(horizontal: false, vertical: true)
       Spacer(minLength: 0)
       Button { remove(meal) } label: {
        Image(systemName: "xmark").font(.system(size: 9, weight: .semibold)).foregroundStyle(LifePalette.bronze)
       }.buttonStyle(.plain).accessibilityLabel("Remove \(slot) on \(day.formatted(date: .abbreviated, time: .omitted))")
      }
     } else {
      Text("\(slot): Not planned").font(.caption).foregroundStyle(LifePalette.muted)
     }
    }
   }
  }
  .padding(14)
  .frame(maxWidth: .infinity, minHeight: 150, alignment: .topLeading)
  .background(LifePalette.panelRaised, in: RoundedRectangle(cornerRadius: 14))
  .overlay(RoundedRectangle(cornerRadius: 14).stroke(LifePalette.bronze.opacity(0.10), lineWidth: 1))
 }
 private func addSelectedRecipe() {
  guard let recipe = selectedRecipe else { return }
  add(recipe)
  selectedRecipeID = ""
 }
 private func shiftWeek(_ amount: Int) {
  guard let next = calendar.date(byAdding: .weekOfYear, value: amount, to: weekStart) else { return }
  weekAnchor = next
  selectedDate = next
 }
 private func add(_ recipe: NativeRecipe) {
  var updated = meals
  let dateKey = stamp(selectedDate)
  updated.removeAll { $0.date == dateKey && $0.slot == selectedSlot }
  updated.append(PlannedRecipe(recipeID: recipe.id, name: recipe.name, date: dateKey, slot: selectedSlot))
  mealsJSON = encode(updated)
 }
 private func remove(_ meal: PlannedRecipe) {
  mealsJSON = encode(meals.filter { $0.id != meal.id })
 }
 private func addWeekGroceries() {
  var items = (try? JSONDecoder().decode([NativeGroceryItem].self, from: Data(groceriesJSON.utf8))) ?? []
  let ids = Set(weekMeals.map(\.recipeID))
  let ingredients = RecipeData.all.filter { ids.contains($0.id) }.flatMap(\.ingredients)
  for ingredient in Set(ingredients) where !items.contains(where: { $0.name.localizedCaseInsensitiveCompare(ingredient) == .orderedSame }) {
   items.append(NativeGroceryItem(name: ingredient))
  }
  groceriesJSON = encode(items)
  pendingKrogerIngredientsJSON = encode(Array(Set(ingredients)))
 }
 private func encode<T: Encodable>(_ value: T) -> String {
  String(data: (try? JSONEncoder().encode(value)) ?? Data("[]".utf8), encoding: .utf8) ?? "[]"
 }
}

/// Loads the original recipe site's Open Graph image and keeps a local copy for offline viewing.
private struct RecipeSourceImage: View {
 let sourceURL: String
 let height: CGFloat
 @State private var image: UIImage?
 @State private var attempted = false

 var body: some View {
  ZStack {
   RoundedRectangle(cornerRadius: 12).fill(RecipeStyle.raised)
   if let image {
    Image(uiImage: image).resizable().scaledToFill()
   } else {
    VStack(spacing: 7) {
     Image(systemName: attempted ? "fork.knife" : "photo")
      .font(.system(size: 24)).foregroundStyle(RecipeStyle.bronze.opacity(0.8))
     if attempted { Text("Photo unavailable").font(.caption2).foregroundStyle(RecipeStyle.muted) }
    }
   }
  }
  .frame(maxWidth: .infinity).frame(height: height).clipShape(RoundedRectangle(cornerRadius: 12))
  .task(id: sourceURL) { await loadOriginalImage() }
  .accessibilityLabel("Recipe photo")
 }

 @MainActor
 private func loadOriginalImage() async {
  guard !sourceURL.isEmpty, let pageURL = URL(string: sourceURL),
        ["http", "https"].contains(pageURL.scheme?.lowercased() ?? "") else {
   attempted = true
   return
  }
  let cacheDirectory = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first!
   .appendingPathComponent("RecipeSourceImages", isDirectory: true)
  let cacheKey = Data(sourceURL.utf8).base64EncodedString()
   .replacingOccurrences(of: "/", with: "_").replacingOccurrences(of: "+", with: "-")
  let cachedFile = cacheDirectory.appendingPathComponent(cacheKey + ".img")
  if let data = try? Data(contentsOf: cachedFile), let cachedImage = UIImage(data: data) {
   image = cachedImage
   attempted = true
   return
  }

  do {
   var request = URLRequest(url: pageURL)
   request.timeoutInterval = 18
   request.setValue("text/html,application/xhtml+xml", forHTTPHeaderField: "Accept")
   request.setValue("Mozilla/5.0 (compatible; MyLifeOS/1.0)", forHTTPHeaderField: "User-Agent")
   let (htmlData, response) = try await URLSession.shared.data(for: request)
   guard !Task.isCancelled,
         let http = response as? HTTPURLResponse,
         (200..<400).contains(http.statusCode),
         let html = String(data: htmlData, encoding: .utf8) else {
    throw URLError(.badServerResponse)
   }

   var imageURL = recipeImageURL(from: html, pageURL: pageURL)
   if imageURL == nil {
    imageURL = metadataImageURL(from: html, pageURL: pageURL)
   }
   if imageURL == nil {
    imageURL = imageTagURL(from: html, pageURL: pageURL)
   }
   guard let imageURL, ["http", "https"].contains(imageURL.scheme?.lowercased() ?? "") else {
    throw URLError(.badServerResponse)
   }

   var imageRequest = URLRequest(url: imageURL)
   imageRequest.timeoutInterval = 18
   imageRequest.setValue("image/avif,image/webp,image/apng,image/*,*/*;q=0.8", forHTTPHeaderField: "Accept")
   let (photoData, photoResponse) = try await URLSession.shared.data(for: imageRequest)
   guard !Task.isCancelled,
         let photoHTTP = photoResponse as? HTTPURLResponse,
         (200..<400).contains(photoHTTP.statusCode),
         let downloadedImage = UIImage(data: photoData),
         downloadedImage.size.width > 40,
         downloadedImage.size.height > 40 else {
    throw URLError(.cannotDecodeContentData)
   }
   try FileManager.default.createDirectory(at: cacheDirectory, withIntermediateDirectories: true)
   try photoData.write(to: cachedFile, options: .atomic)
   image = downloadedImage
  } catch {
   // Keep the styled placeholder when the recipe source blocks or omits a usable photo.
  }
  attempted = true
 }

 private func recipeImageURL(from html: String, pageURL: URL) -> URL? {
  let scriptPattern = #"<script\b[^>]*type\s*=\s*["']application/ld\+json["'][^>]*>([\s\S]*?)</script>"#
  guard let regex = try? NSRegularExpression(pattern: scriptPattern, options: [.caseInsensitive]) else { return nil }
  let fullRange = NSRange(html.startIndex..., in: html)
  for match in regex.matches(in: html, range: fullRange) {
   guard let range = Range(match.range(at: 1), in: html) else { continue }
   let json = String(html[range]).trimmingCharacters(in: .whitespacesAndNewlines)
   guard let data = json.data(using: .utf8),
         let object = try? JSONSerialization.jsonObject(with: data, options: [.fragmentsAllowed]),
         let candidate = imageValue(inRecipeNode: object),
         let url = normalizedImageURL(candidate, relativeTo: pageURL) else { continue }
   return url
  }
  return nil
 }

 private func imageValue(inRecipeNode value: Any) -> String? {
  if let dictionary = value as? [String: Any] {
   let typeValue = dictionary["@type"]
   let types = (typeValue as? [String]) ?? (typeValue as? String).map { [$0] } ?? []
   if types.contains(where: { $0.caseInsensitiveCompare("Recipe") == .orderedSame }) {
    for key in ["image", "thumbnailUrl"] {
     if let candidate = imageString(dictionary[key]) { return candidate }
    }
   }
   for child in dictionary.values {
    if let candidate = imageValue(inRecipeNode: child) { return candidate }
   }
  } else if let array = value as? [Any] {
   for child in array {
    if let candidate = imageValue(inRecipeNode: child) { return candidate }
   }
  }
  return nil
 }

 private func imageString(_ value: Any?) -> String? {
  guard let value else { return nil }
  if let string = value as? String, !string.isEmpty { return string }
  if let array = value as? [Any] {
   for item in array {
    if let candidate = imageString(item) { return candidate }
   }
  }
  if let dictionary = value as? [String: Any] {
   for key in ["url", "contentUrl", "@id"] {
    if let candidate = imageString(dictionary[key]) { return candidate }
   }
  }
  return nil
 }

 private func metadataImageURL(from html: String, pageURL: URL) -> URL? {
  let patterns = [
   #"<meta\b(?=[^>]*\bproperty\s*=\s*["']og:image(?::url)?["'])(?=[^>]*\bcontent\s*=\s*["']([^"']+)["'])[^>]*>"#,
   #"<meta\b(?=[^>]*\bcontent\s*=\s*["']([^"']+)["'])(?=[^>]*\bproperty\s*=\s*["']og:image(?::url)?["'])[^>]*>"#,
   #"<meta\b(?=[^>]*\bname\s*=\s*["']twitter:image(?::src)?["'])(?=[^>]*\bcontent\s*=\s*["']([^"']+)["'])[^>]*>"#,
   #"<meta\b(?=[^>]*\bitemprop\s*=\s*["']image["'])(?=[^>]*\bcontent\s*=\s*["']([^"']+)["'])[^>]*>"#
  ]
  for pattern in patterns {
   guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]),
         let match = regex.firstMatch(in: html, range: NSRange(html.startIndex..., in: html)),
         let range = Range(match.range(at: 1), in: html),
         let url = normalizedImageURL(String(html[range]), relativeTo: pageURL) else { continue }
   return url
  }
  return nil
 }

 private func imageTagURL(from html: String, pageURL: URL) -> URL? {
  let pattern = #"<img\b(?=[^>]*\b(?:src|data-src|data-lazy-src)\s*=\s*["']([^"']+)["'])[^>]*>"#
  guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else { return nil }
  for match in regex.matches(in: html, range: NSRange(html.startIndex..., in: html)) {
   guard let range = Range(match.range(at: 1), in: html),
         let url = normalizedImageURL(String(html[range]), relativeTo: pageURL),
         !url.absoluteString.lowercased().contains("logo"),
         !url.absoluteString.lowercased().contains("avatar"),
         !url.absoluteString.lowercased().contains("icon") else { continue }
   return url
  }
  return nil
 }

 private func normalizedImageURL(_ rawValue: String, relativeTo pageURL: URL) -> URL? {
  let cleaned = rawValue
   .replacingOccurrences(of: "&amp;", with: "&")
   .replacingOccurrences(of: "\\/", with: "/")
   .trimmingCharacters(in: .whitespacesAndNewlines)
  guard !cleaned.isEmpty,
        let url = URL(string: cleaned, relativeTo: pageURL)?.absoluteURL,
        ["http", "https"].contains(url.scheme?.lowercased() ?? "") else { return nil }
  return url
 }
}

/// Two-sided recipe tile. Tap anywhere to rotate; use the back action for full details.
private struct FlippingRecipeCard: View {
 let recipe: NativeRecipe
 let isSaved: Bool
 let onOpen: () -> Void
 @State private var flipped = false

 var body: some View {
  ZStack {
   front
    .opacity(flipped ? 0 : 1)
    .rotation3DEffect(.degrees(flipped ? -180 : 0), axis: (x: 0, y: 1, z: 0))
   back
    .opacity(flipped ? 1 : 0)
    .rotation3DEffect(.degrees(flipped ? 0 : 180), axis: (x: 0, y: 1, z: 0))
  }
  .frame(maxWidth: .infinity).frame(height: 310)
  .background(RecipeStyle.panel, in: RoundedRectangle(cornerRadius: 14))
  .clipShape(RoundedRectangle(cornerRadius: 14))
  .overlay(RoundedRectangle(cornerRadius: 14).stroke(RecipeStyle.bronze.opacity(0.28)))
  .rotation3DEffect(.degrees(flipped ? 0 : 0), axis: (x: 0, y: 1, z: 0))
  .contentShape(RoundedRectangle(cornerRadius: 14))
  .onTapGesture { withAnimation(.spring(response: 0.48, dampingFraction: 0.82)) { flipped.toggle() } }
  .accessibilityElement(children: .contain)
  .accessibilityLabel("\(recipe.name), tap to flip recipe card")
 }

 private var front: some View {
  VStack(alignment: .leading, spacing: 8) {
   RecipeSourceImage(sourceURL: recipe.sourceUrl, height: 150)
   HStack {
    Text(recipe.cuisine.uppercased()).font(.system(size: 9, weight: .bold)).tracking(1).foregroundStyle(RecipeStyle.bronze)
    Spacer()
    if isSaved { Image(systemName: "heart.fill").foregroundStyle(RecipeStyle.rose) }
   }
   Text(recipe.name).font(.system(size: 18, design: .serif)).foregroundStyle(RecipeStyle.cream)
    .multilineTextAlignment(.leading).lineLimit(2).frame(maxWidth: .infinity, minHeight: 48, alignment: .topLeading)
   HStack {
    Text(recipe.category)
    Spacer()
    Label(recipe.time, systemImage: "clock")
   }.font(.caption2).foregroundStyle(RecipeStyle.muted)
   HStack {
    Text("TAP TO FLIP").font(.system(size: 9, weight: .bold)).tracking(1.2)
    Spacer()
    Image(systemName: "arrow.2.squarepath")
   }.foregroundStyle(RecipeStyle.rose).font(.caption2)
  }.padding(12).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
 }

 private var back: some View {
  VStack(alignment: .leading, spacing: 10) {
   HStack {
    Text("THE RECIPE").font(.system(size: 10, weight: .bold)).tracking(1.5).foregroundStyle(RecipeStyle.bronze)
    Spacer()
    Image(systemName: "arrow.uturn.backward").foregroundStyle(RecipeStyle.rose)
   }
   Text(recipe.name).font(.system(size: 19, design: .serif)).foregroundStyle(RecipeStyle.cream).lineLimit(2)
   HStack {
    Label(recipe.time, systemImage: "clock")
    Label("\(recipe.ingredients.count) ingredients", systemImage: "basket")
   }.font(.caption2).foregroundStyle(RecipeStyle.muted)
   Text("INGREDIENTS").font(.system(size: 9, weight: .bold)).tracking(1.2).foregroundStyle(RecipeStyle.bronze)
   VStack(alignment: .leading, spacing: 4) {
    ForEach(Array(recipe.ingredients.prefix(6)), id: \.self) { ingredient in
     Text("•  \(ingredient.capitalized)").font(.caption).foregroundStyle(RecipeStyle.cream).lineLimit(1)
    }
   }
   Spacer(minLength: 0)
   Button(action: onOpen) {
    Label("View full recipe", systemImage: "book.open")
     .font(.caption.weight(.semibold)).frame(maxWidth: .infinity).padding(.vertical, 10)
   }.buttonStyle(.borderedProminent).tint(RecipeStyle.rose)
   Text("TAP TO FLIP BACK").font(.system(size: 8, weight: .bold)).tracking(1).foregroundStyle(RecipeStyle.muted).frame(maxWidth: .infinity)
  }.padding(14).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
 }
}
