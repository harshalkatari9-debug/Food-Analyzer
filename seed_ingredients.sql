-- Seed data for common food ingredients
-- This provides a baseline ingredient database for the analyzer

USE food_analyzer;

-- ============================================================
-- HARMFUL INGREDIENTS
-- ============================================================

INSERT INTO ingredients (canonical_name, synonyms, risk_level, category, notes, common_uses, health_effects) VALUES
('Sodium Nitrite', '["sodium nitrite","e250","nitrite"]', 'harmful', 'Preservative', 
    'Used as a preservative and color fixative in processed meats. Linked to cancer risk when consumed regularly.',
    'Hot dogs, bacon, deli meats, cured meats',
    'May form carcinogenic nitrosamines; linked to increased cancer risk'),

('Sodium Nitrate', '["sodium nitrate","e251","nitrate"]', 'harmful', 'Preservative',
    'Similar to sodium nitrite, converts to nitrite in the body. Associated with health risks.',
    'Processed meats, cured fish',
    'Converts to nitrite; potential carcinogen; cardiovascular concerns'),

('Artificial Color Red 40', '["red 40","allura red","e129","red dye 40"]', 'harmful', 'Color',
    'Synthetic azo dye made from petroleum. Linked to hyperactivity in children.',
    'Candy, beverages, baked goods, cereals',
    'Hyperactivity in children; potential allergen; behavioral issues'),

('Artificial Color Yellow 5', '["yellow 5","tartrazine","e102"]', 'harmful', 'Color',
    'Synthetic lemon yellow azo dye. Can cause allergic reactions and hyperactivity.',
    'Soft drinks, candy, chips, desserts',
    'Allergic reactions; hyperactivity; asthma exacerbation'),

('Artificial Color Yellow 6', '["yellow 6","sunset yellow","e110"]', 'harmful', 'Color',
    'Orange-yellow synthetic dye. Similar concerns to other artificial colors.',
    'Candy, sauces, baked goods',
    'Allergic reactions; hyperactivity; tumor growth in animal studies'),

('BHA (Butylated Hydroxyanisole)', '["bha","e320","butylated hydroxyanisole"]', 'harmful', 'Preservative',
    'Synthetic antioxidant. Classified as possible human carcinogen.',
    'Cereals, chewing gum, potato chips, oils',
    'Possible carcinogen; endocrine disruption; reproductive effects'),

('BHT (Butylated Hydroxytoluene)', '["bht","e321","butylated hydroxytoluene"]', 'harmful', 'Preservative',
    'Synthetic antioxidant preservative. Potential health concerns.',
    'Cereals, snack foods, preserved meats',
    'Possible carcinogen; liver and kidney effects; allergic reactions'),

('Trans Fats', '["trans fat","partially hydrogenated oil","hydrogenated oil"]', 'harmful', 'Fat',
    'Artificially created fats that raise bad cholesterol. Banned in many countries.',
    'Margarine, fried foods, baked goods (historical)',
    'Heart disease; raises LDL cholesterol; lowers HDL; inflammation'),

('High Fructose Corn Syrup', '["hfcs","high-fructose corn syrup","corn syrup","glucose-fructose syrup"]', 'harmful', 'Sweetener',
    'Highly processed sweetener linked to obesity and metabolic issues.',
    'Sodas, sweets, processed foods, condiments',
    'Obesity; diabetes; fatty liver disease; metabolic syndrome'),

('Monosodium Glutamate (MSG)', '["msg","monosodium glutamate","e621","glutamic acid"]', 'harmful', 'Flavor Enhancer',
    'Flavor enhancer that can cause reactions in sensitive individuals.',
    'Processed foods, soups, snacks, Chinese food',
    'Headaches; nausea; sensitivity reactions; obesity link'),

('Potassium Bromate', '["potassium bromate","bromated flour"]', 'harmful', 'Flour Treatment',
    'Oxidizing agent banned in many countries due to cancer concerns.',
    'Bread, baked goods (banned in EU, Canada)',
    'Carcinogen; kidney damage; thyroid effects'),

('Propyl Paraben', '["propylparaben","e216"]', 'harmful', 'Preservative',
    'Preservative with potential endocrine-disrupting properties.',
    'Baked goods, beverages, some cosmetics',
    'Endocrine disruption; reproductive effects; breast cancer concerns');

-- ============================================================
-- MODERATE RISK INGREDIENTS
-- ============================================================

INSERT INTO ingredients (canonical_name, synonyms, risk_level, category, notes, common_uses, health_effects) VALUES
('Sugar', '["sugar","sucrose","white sugar","cane sugar","refined sugar"]', 'moderate', 'Sweetener',
    'Refined carbohydrate. Excessive consumption linked to various health issues.',
    'Nearly all processed foods, desserts, beverages',
    'Weight gain; diabetes; tooth decay; inflammation when excessive'),

('Corn Syrup', '["corn syrup","glucose syrup","light corn syrup"]', 'moderate', 'Sweetener',
    'Liquid sweetener derived from corn. Less harmful than HFCS but still high in calories.',
    'Candy, baked goods, ice cream, soft drinks',
    'Blood sugar spikes; weight gain; tooth decay'),

('Salt', '["salt","sodium chloride","table salt","sea salt"]', 'moderate', 'Seasoning',
    'Essential mineral but excessive intake linked to health problems.',
    'Nearly all processed foods, condiments, snacks',
    'High blood pressure; heart disease; stroke when excessive'),

('Sodium Benzoate', '["sodium benzoate","e211","benzoate of soda"]', 'moderate', 'Preservative',
    'Common preservative. Can form benzene when combined with vitamin C.',
    'Soft drinks, pickles, sauces, fruit juices',
    'Possible benzene formation; allergic reactions; hyperactivity link'),

('Potassium Sorbate', '["potassium sorbate","e202"]', 'moderate', 'Preservative',
    'Generally recognized as safe, but can cause allergic reactions in some.',
    'Wine, cheese, dried fruits, baked goods',
    'Generally safe; occasional allergic reactions; skin irritation'),

('Carrageenan', '["carrageenan","e407"]', 'moderate', 'Thickener',
    'Seaweed-derived thickener. Some concerns about digestive inflammation.',
    'Dairy products, ice cream, almond milk, processed meats',
    'Possible digestive inflammation; bloating; controversy over safety'),

('Maltodextrin', '["maltodextrin"]', 'moderate', 'Thickener/Filler',
    'Highly processed carbohydrate. Spikes blood sugar rapidly.',
    'Processed foods, sauces, snacks, sports drinks',
    'High glycemic index; blood sugar spikes; gut bacteria alteration'),

('Caramel Color', '["caramel color","e150","caramel coloring"]', 'moderate', 'Color',
    'Widely used coloring. Some types may contain concerning byproducts.',
    'Colas, baked goods, sauces, beer',
    'Type IV may contain 4-MEI (possible carcinogen); generally safe in moderation'),

('Natural Flavors', '["natural flavors","natural flavoring","natural flavor"]', 'moderate', 'Flavor',
    'Vague term that can include many ingredients. Generally safe but non-transparent.',
    'Nearly all processed foods',
    'Generally recognized as safe; lack of transparency; potential allergens'),

('Artificial Flavors', '["artificial flavors","artificial flavoring","artificial flavor"]', 'moderate', 'Flavor',
    'Synthetic flavoring compounds. Safety varies by specific chemical used.',
    'Candy, beverages, snacks, desserts',
    'Variable safety profile; some linked to health concerns; lack of transparency'),

('Modified Food Starch', '["modified food starch","modified starch","modified corn starch"]', 'moderate', 'Thickener',
    'Chemically altered starch. Generally safe but processing concerns.',
    'Sauces, soups, frozen foods, baked goods',
    'Generally safe; blood sugar impact; possible digestive issues'),

('Soy Lecithin', '["soy lecithin","lecithin","e322"]', 'moderate', 'Emulsifier',
    'Common emulsifier from soybeans. Generally safe but GMO concerns.',
    'Chocolate, baked goods, margarine, supplements',
    'Generally safe; possible GMO source; rare allergic reactions'),

('Palm Oil', '["palm oil","palm kernel oil"]', 'moderate', 'Fat',
    'High in saturated fat. Environmental concerns with production.',
    'Processed foods, snacks, margarine, baked goods',
    'High saturated fat; raises LDL cholesterol; environmental concerns');

-- ============================================================
-- SAFE INGREDIENTS
-- ============================================================

INSERT INTO ingredients (canonical_name, synonyms, risk_level, category, notes, common_uses, health_effects) VALUES
('Water', '["water","purified water","filtered water","h2o"]', 'safe', 'Base',
    'Essential for life. Most common food ingredient.',
    'Nearly all foods and beverages',
    'Essential for hydration; no adverse effects; vital for health'),

('Citric Acid', '["citric acid","e330"]', 'safe', 'Preservative/Acidulant',
    'Natural acid from citrus fruits. Generally recognized as safe.',
    'Beverages, candy, jams, canned goods',
    'Safe; natural preservative; may help iron absorption'),

('Ascorbic Acid (Vitamin C)', '["ascorbic acid","vitamin c","e300"]', 'safe', 'Preservative/Vitamin',
    'Essential vitamin and natural antioxidant.',
    'Fortified foods, beverages, supplements',
    'Essential nutrient; antioxidant; immune support; safe at normal levels'),

('Pectin', '["pectin","fruit pectin","e440"]', 'safe', 'Thickener',
    'Natural fiber from fruits. Used as thickener and gelling agent.',
    'Jams, jellies, yogurt, fruit preparations',
    'Soluble fiber; may lower cholesterol; digestive benefits'),

('Baking Soda', '["baking soda","sodium bicarbonate","bicarbonate of soda"]', 'safe', 'Leavening',
    'Natural mineral salt used as leavening agent.',
    'Baked goods, antacids',
    'Safe; aids digestion; neutralizes acidity'),

('Vanilla Extract', '["vanilla extract","vanilla","pure vanilla"]', 'safe', 'Flavor',
    'Natural flavoring from vanilla beans.',
    'Baked goods, desserts, ice cream',
    'Natural; safe; contains antioxidants; mood enhancing'),

('Cinnamon', '["cinnamon","ground cinnamon"]', 'safe', 'Spice',
    'Natural spice with health benefits.',
    'Baked goods, cereals, desserts',
    'Anti-inflammatory; antioxidants; blood sugar regulation'),

('Turmeric', '["turmeric","curcuma","e100"]', 'safe', 'Spice/Color',
    'Natural spice and coloring with anti-inflammatory properties.',
    'Curry, mustard, cheese, supplements',
    'Anti-inflammatory; antioxidant; brain health; joint health'),

('Guar Gum', '["guar gum","e412"]', 'safe', 'Thickener',
    'Natural fiber from guar beans. Generally safe.',
    'Ice cream, sauces, baked goods, gluten-free products',
    'Soluble fiber; may aid digestion; safe in normal amounts'),

('Xanthan Gum', '["xanthan gum","e415"]', 'safe', 'Thickener',
    'Natural thickener produced by fermentation. Safe for most people.',
    'Salad dressings, sauces, gluten-free baking',
    'Generally safe; may aid blood sugar control; rare digestive issues'),

('Beta-Carotene', '["beta-carotene","beta carotene","e160a"]', 'safe', 'Color/Vitamin',
    'Natural orange pigment and vitamin A precursor.',
    'Orange juice, margarine, cheese, supplements',
    'Vitamin A source; antioxidant; eye health; immune support'),

('Tocopherol (Vitamin E)', '["tocopherol","vitamin e","mixed tocopherols","e306"]', 'safe', 'Preservative/Vitamin',
    'Essential vitamin and natural antioxidant preservative.',
    'Oils, nuts, fortified foods, supplements',
    'Essential nutrient; antioxidant; skin health; safe'),

('Yeast', '["yeast","bakers yeast","nutritional yeast"]', 'safe', 'Leavening/Flavor',
    'Natural microorganism used in baking and as nutrient source.',
    'Bread, pizza dough, beer, supplements',
    'B vitamins; protein; minerals; probiotic benefits'),

('Whole Wheat Flour', '["whole wheat flour","whole grain flour","graham flour"]', 'safe', 'Base',
    'Flour made from whole wheat grains. Nutritious and high in fiber.',
    'Bread, pasta, baked goods',
    'Fiber; B vitamins; minerals; supports digestive health'),

('Olive Oil', '["olive oil","extra virgin olive oil","evoo"]', 'safe', 'Fat',
    'Healthy monounsaturated fat with numerous health benefits.',
    'Cooking, salad dressings, marinades',
    'Heart healthy; anti-inflammatory; antioxidants; longevity');

-- ============================================================
-- Summary Statistics
-- ============================================================
SELECT 
    'Ingredient database seeded successfully!' as message,
    (SELECT COUNT(*) FROM ingredients WHERE risk_level = 'harmful') as harmful_ingredients,
    (SELECT COUNT(*) FROM ingredients WHERE risk_level = 'moderate') as moderate_ingredients,
    (SELECT COUNT(*) FROM ingredients WHERE risk_level = 'safe') as safe_ingredients,
    (SELECT COUNT(*) FROM ingredients) as total_ingredients;

