import 'package:ecowaste/model/material_info.dart';
import 'package:uuid/uuid.dart';
import 'firebase/firebase_firestore_service.dart';

const _collectionName = 'materials';

class MaterialInfoService {
  final FirestoreService<MaterialInfo> _firestoreService =
      FirestoreService<MaterialInfo>(
    collectionName: _collectionName,
    fromJson: (json) => MaterialInfo.fromJson(json),
    toJson: (report) => report.toJson(),
  );

  Stream<List<MaterialInfo>> get materialInfoStream =>
      _firestoreService.observeDocuments();

  Future<void> createMaterialInfoDocument(MaterialInfo material) {
    return _firestoreService.addDocument(material, material.id);
  }

  Future<void> updateMaterialInfoDocument(MaterialInfo materialInfo) {
    return _firestoreService.updateDocumentById(materialInfo, materialInfo.id);
  }

  Future<void> deleteMaterialInfoDocument(String materialInfoId) {
    return _firestoreService.deleteDocumentById(materialInfoId);
  }

  Stream<MaterialInfo?> getMaterialInfoStreamById(String materialInfoId) {
    return _firestoreService.observeDocument(materialInfoId);
  }

  // This is a local copy of the materials info used to
  // populate the Firestore database with materials info.
  void fillFireStoreWithMaterials() async {
    List<List<String>> materials = [
      [
        "Plastic Bottles",
        "450",
        "100-150",
        "0",
        "4",
        "3-4",
        "Packaging, beverages"
      ],
      ["Glass", "1,000+", "20-50", "0", "1", "0.3-0.5", "Containers, windows"],
      [
        "Electronics",
        "1-2",
        "2,000-3,000",
        "2",
        "5",
        "15-25",
        "Consumer electronics"
      ],
      ["Aluminum Cans", "200", "1-2", "0", "1", "10-15", "Beverage cans"],
      ["Paper", "2-6", "10-20", "0", "1", "1-2", "Packaging, writing"],
      ["Cardboard", "2-5", "50-100", "0", "1", "0.5-1", "Shipping, storage"],
      ["Food Waste", "0.3-2", "150-300", "0", "2", "1-2", "Organic material"],
      ["Steel", "infinity", "50-80", "0", "1", "2-3", "Construction, tools"],
      [
        "Wood",
        "5-15",
        "50-150",
        "0",
        "1",
        "0.2-0.5",
        "Furniture, construction"
      ],
      ["Tires", "50-80", "5-10", "0", "3", "2-3", "Vehicles"],
      [
        "Batteries",
        "100+",
        "500-1,000",
        "4",
        "5",
        "10-15",
        "Electronics, vehicles"
      ],
      ["Clothes (Cotton)", "1-5", "10,000-20,000", "0", "1", "2-3", "Apparel"],
      [
        "Clothes (Synthetic)",
        "20-200",
        "50-100",
        "0",
        "3",
        "2-4",
        "Apparel, upholstery"
      ],
      ["Plastic Bags", "10-20", "100-150", "0", "4", "3", "Packaging"],
      ["Styrofoam", "500+", "50-80", "0", "5", "4-5", "Packaging, insulation"],
      [
        "Copper Wiring",
        "infinity",
        "10-20",
        "0",
        "2",
        "3",
        "Electronics, construction"
      ],
      [
        "Disposable Diapers",
        "250-500",
        "200-400",
        "0",
        "4",
        "3-4",
        "Sanitation"
      ],
      ["Rubber", "50-80", "50-100", "0", "3", "2", "Tires, seals"],
      ["Cement", "infinity", "150-200", "0", "1", "0.9-1.2", "Construction"],
      [
        "Electronics PCBs",
        "1-2",
        "2,000-3,000",
        "3",
        "5",
        "20-25",
        "Circuits, electronics"
      ],
      [
        "Leather",
        "25-40",
        "15,000-20,000",
        "0",
        "2",
        "3-4",
        "Clothing, accessories"
      ],
      ["Cigarette Butts", "10-12", "10-15", "0", "3", "0.5-1", "Smoking waste"],
      [
        "Fishing Nets (Nylon)",
        "600+",
        "50-100",
        "0",
        "4",
        "5",
        "Fishing equipment"
      ],
      [
        "Polyester Fabrics",
        "20-200",
        "50-100",
        "0",
        "3",
        "2-3",
        "Clothing, upholstery"
      ],
      ["PVC Pipes", "100+", "10-20", "0", "4", "2", "Plumbing, construction"],
      ["Foam Mattresses", "50-80", "100-150", "0", "3", "4", "Furniture"],
      ["Plastic Straws", "200+", "50-100", "0", "4", "3", "Single-use items"],
      ["Tin Cans", "50-100", "5-10", "0", "2", "1-2", "Food packaging"],
      ["Aerosol Cans", "50+", "10-20", "0", "3", "5", "Pressurized products"],
      [
        "Solar Panels",
        "10-30",
        "1,000-1,500",
        "0",
        "1",
        "20",
        "Renewable energy"
      ],
      ["Ink Cartridges", "500+", "500-1,000", "1", "4", "5", "Printing"],
      ["Car Batteries", "100+", "1,000-2,000", "3", "5", "15-20", "Vehicles"],
      [
        "Fluorescent Lamps (CFL)",
        "10-20",
        "200-300",
        "2",
        "4",
        "5",
        "Lighting"
      ],
      [
        "Wind Turbine Blades",
        "500+",
        "300-500",
        "0",
        "2",
        "10-15",
        "Energy generation"
      ],
      ["Ceramics", "infinity", "10-20", "0", "1", "0.5", "Dishes, tiles"],
      [
        "Plastic Toys",
        "400+",
        "100-200",
        "0",
        "3",
        "2-3",
        "Children's products"
      ],
      [
        "Lithium Batteries",
        "100+",
        "500-800",
        "3",
        "5",
        "15-20",
        "Electronics"
      ],
      [
        "Rubber Gloves",
        "50-100",
        "50-100",
        "0",
        "3",
        "2",
        "Medical, household"
      ],
      ["Asphalt", "infinity", "50-100", "0", "1", "1-2", "Road construction"],
      ["Oil Filters", "100+", "10-20", "1", "4", "3-5", "Vehicle maintenance"],
      ["Brick", "infinity", "20-50", "0", "1", "0.2-0.5", "Construction"],
      [
        "Styrene Foam (EPS)",
        "500+",
        "50-100",
        "0",
        "5",
        "4",
        "Packaging, insulation"
      ],
      [
        "Plastic Utensils",
        "400+",
        "100-150",
        "0",
        "4",
        "2-3",
        "Single-use items"
      ],
      ["Glass Wool", "infinity", "50-100", "0", "3", "2-3", "Insulation"],
      [
        "Carbon Fiber",
        "infinity",
        "100-150",
        "0",
        "2",
        "10",
        "Aerospace, sports equipment"
      ],
      ["Synthetic Rubber", "50-80", "50-100", "0", "3", "2-3", "Tires, seals"],
      ["Cotton Swabs", "300+", "50-100", "0", "4", "1-2", "Personal hygiene"],
      ["Paint Containers", "100+", "20-50", "1", "5", "5", "Paint storage"],
      [
        "Plastic Film",
        "200-300",
        "100-200",
        "0",
        "4",
        "3",
        "Food wrapping, packaging"
      ],
      [
        "Synthetic Sponges",
        "100-200",
        "50-100",
        "0",
        "3",
        "2-3",
        "Cleaning tools"
      ],
      [
        "Copper Pipes",
        "infinity",
        "10-20",
        "0",
        "1",
        "2-3",
        "Plumbing, construction"
      ],
      [
        "Lead-Based Paint Debris",
        "50-100",
        "5-10",
        "1",
        "5",
        "5",
        "Old construction material"
      ],
      [
        "Polypropylene Bags",
        "10-20",
        "50-100",
        "0",
        "3",
        "2",
        "Reusable shopping bags"
      ],
      ["Fiberglass", "infinity", "20-50", "0", "2", "1-2", "Insulation, boats"],
      ["PVC Flooring", "100+", "50-100", "0", "4", "3-4", "Interior design"],
      [
        "Asbestos",
        "infinity",
        "50-100",
        "3",
        "5",
        "2",
        "Old insulation, roofing"
      ],
      [
        "Polyurethane Foam",
        "500+",
        "100-200",
        "0",
        "4",
        "4",
        "Cushions, insulation"
      ],
      ["Silicone", "50-100", "100-200", "0", "2", "3", "Sealants, cookware"],
      ["Thermocol", "500+", "50-100", "0", "5", "3-4", "Packaging, crafts"],
      [
        "Construction Debris",
        "infinity",
        "50-100",
        "0",
        "1",
        "0.5-1",
        "Building materials"
      ],
      ["Nylon Ropes", "30-40", "50-100", "0", "3", "2-3", "Fishing, climbing"],
      ["CDs and DVDs", "100-200", "50-100", "0", "3", "2", "Data storage"],
      [
        "Polycarbonate (PC)",
        "100+",
        "100-150",
        "0",
        "4",
        "3-4",
        "Bottles, electronics"
      ],
      [
        "Adhesive Tapes",
        "50-100",
        "20-50",
        "0",
        "3",
        "2",
        "Packaging, sealing"
      ],
      [
        "Shredded Paper",
        "2-6",
        "10-20",
        "0",
        "1",
        "0.5",
        "Recycled paper production"
      ],
      ["Ink Toner", "500+", "200-300", "1", "4", "5", "Printing"],
      [
        "Metal Scraps (Iron)",
        "infinity",
        "5-10",
        "0",
        "1",
        "2",
        "Construction, recycling"
      ],
      [
        "Rubber Bands",
        "50-100",
        "50-100",
        "0",
        "3",
        "1-2",
        "Binding, stationery"
      ],
      ["Plastic Wrap", "200-300", "50-100", "0", "4", "2-3", "Food packaging"],
      ["Glass Mirrors", "infinity", "20-50", "0", "1", "0.5", "Decor, optics"],
      [
        "Synthetic Leather",
        "100-200",
        "100-150",
        "0",
        "3",
        "2-3",
        "Furniture, clothing"
      ],
      [
        "Bamboo Products",
        "1-5",
        "20-30",
        "0",
        "1",
        "0.1-0.3",
        "Eco-friendly alternatives"
      ],
      ["Wool Clothing", "1-5", "20-50", "0", "1", "1-2", "Apparel, textiles"],
      [
        "Corrugated Iron Sheets",
        "infinity",
        "10-20",
        "0",
        "1",
        "1-2",
        "Roofing, construction"
      ],
      [
        "Plastic Buckets",
        "100-200",
        "50-100",
        "0",
        "3",
        "2",
        "Storage, household"
      ],
      ["Ceramic Plates", "infinity", "10-20", "0", "1", "0.2", "Dining, decor"],
      [
        "Zinc Sheets",
        "infinity",
        "10-20",
        "0",
        "2",
        "2-3",
        "Roofing, construction"
      ],
      [
        "Styrofoam Cups",
        "500+",
        "50-100",
        "0",
        "5",
        "3-4",
        "Single-use containers"
      ],
      [
        "Glass Bottles",
        "1,000+",
        "20-50",
        "0",
        "1",
        "0.3-0.5",
        "Beverages, storage"
      ],
      ["Plastic Chairs", "100-200", "100-200", "0", "3", "2", "Furniture"],
      [
        "Plastic Lids",
        "200-300",
        "50-100",
        "0",
        "4",
        "2-3",
        "Food and beverage"
      ],
      [
        "Steel Cables",
        "infinity",
        "10-20",
        "0",
        "1",
        "2",
        "Construction, machinery"
      ],
      [
        "Disposable Razors",
        "100-200",
        "50-100",
        "0",
        "3",
        "3",
        "Personal grooming"
      ],
      [
        "Aluminum Foil",
        "200-400",
        "5-10",
        "0",
        "1",
        "1-2",
        "Food wrapping, insulation"
      ],
      [
        "PVC Pipes",
        "100+",
        "50-100",
        "0",
        "4",
        "2-3",
        "Plumbing, construction"
      ],
      [
        "Fiberglass Insulation",
        "infinity",
        "50-100",
        "0",
        "2",
        "1-2",
        "Thermal insulation"
      ],
      [
        "Plastic Cutlery",
        "400+",
        "50-100",
        "0",
        "4",
        "2-3",
        "Single-use utensils"
      ],
      [
        "Synthetic Carpets",
        "20-200",
        "100-200",
        "0",
        "3",
        "3-4",
        "Floor coverings"
      ],
      [
        "Disposable Coffee Cups",
        "200-300",
        "50-100",
        "0",
        "4",
        "2-3",
        "Single-use drinkware"
      ],
      ["Cardboard Tubes", "2-5", "50-100", "0", "1", "0.5", "Packaging"],
      [
        "Polyethylene Sheets",
        "500+",
        "50-100",
        "0",
        "4",
        "3",
        "Construction, agriculture"
      ],
      ["Glass Jars", "1,000+", "20-50", "0", "1", "0.3", "Food storage"],
      [
        "Concrete Blocks",
        "infinity",
        "150-200",
        "0",
        "1",
        "0.9-1.2",
        "Construction"
      ],
      [
        "Iron Nails",
        "infinity",
        "5-10",
        "0",
        "1",
        "0.2",
        "Building, carpentry"
      ],
      [
        "Plastic Coated Paper",
        "10-20",
        "50-100",
        "0",
        "3",
        "2",
        "Packaging, cartons"
      ],
      [
        "Textile Scraps",
        "20-200",
        "50-150",
        "0",
        "3",
        "2-3",
        "Waste from clothing"
      ],
      ["Old Tires", "50-80", "5-10", "0", "3", "2-3", "Recycled materials"],
      [
        "Metal Cans",
        "50-100",
        "10-20",
        "0",
        "1",
        "1-2",
        "Beverage and food storage"
      ],
      [
        "Glass Panels",
        "infinity",
        "20-50",
        "0",
        "1",
        "0.3-0.5",
        "Windows, decor"
      ],
      ["Foam Packaging", "500+", "50-100", "0", "5", "4", "Protective material"]
    ];

    for (int i = 0; i < materials.length; i++) {
      MaterialInfo material = MaterialInfo(
        id: 'material-${i + 1}',
        name: materials[i][0],
        createdByUser: 'EcoWaste',
        createdDate: DateTime.now(),
        description: '',
        decompositionTime: materials[i][1],
        waterLitersToProduce: materials[i][2],
        radiationLevel: int.parse(materials[i][3]),
        environmentToxicity: int.parse(materials[i][4]),
        carbonFootprint: materials[i][5],
        usage: materials[i][6],
      );

      createMaterialInfoDocument(material);

      await Future.delayed(Duration(milliseconds: 50));
      print('Material -----------------------| ${material.name} created');
    }
  }
}
