import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ClusterVisual {
  final IconData? icon;
  final String? svgAsset;
  final String? imageAsset;
  final Color tint;

  const ClusterVisual({
    this.icon,
    this.svgAsset,
    this.imageAsset,
    required this.tint,
  });
}

/// Maps a cluster title to a Salemina-style icon/illustration.
/// Photos are used only for near-perfect matches; everything else gets a
/// distinct Material Icon or SVG so no tile shows a misleading photo.
ClusterVisual visualForCluster(String cluster) {
  final name = cluster.trim();

  bool has(List<String> keys) => keys.any(name.contains);
  bool eq(List<String> keys) => keys.any((k) => name == k);
  bool starts(List<String> keys) => keys.any((k) => name.startsWith(k));

  // --- Sweets / baked (photos for close matches) ---
  if (has(['کیک', 'کلوچه', 'اشترودل', 'پودر کیک'])) {
    return const ClusterVisual(
      imageAsset: 'assets/coloche.png',
      tint: Color(0xFFE8A87C),
    );
  }
  if (eq(['بیسکویت']) || starts(['بیسکویت'])) {
    return const ClusterVisual(
      imageAsset: 'assets/biscuit.jpg',
      tint: Color(0xFFD9A05B),
    );
  }
  if (eq(['ویفر']) || starts(['ویفر'])) {
    return const ClusterVisual(
      icon: Icons.cookie_outlined,
      tint: Color(0xFFC98A4B),
    );
  }
  if (eq(['شیرینی']) || starts(['شیرینی'])) {
    return const ClusterVisual(
      imageAsset: 'assets/saghe.png',
      tint: Color(0xFFE8A87C),
    );
  }
  if (has(['شکلات', 'کاکائو', 'چاکلت', 'سیروپ'])) {
    return const ClusterVisual(
      imageAsset: 'assets/dark_chocolate.png',
      tint: Color(0xFF8D6E63),
    );
  }
  if (eq(['آدامس']) || starts(['آدامس'])) {
    return const ClusterVisual(
      icon: Icons.bubble_chart_outlined,
      tint: Color(0xFF7E57C2),
    );
  }
  if (eq(['دسر']) || starts(['دسر'])) {
    return const ClusterVisual(
      icon: Icons.icecream_outlined,
      tint: Color(0xFFEC407A),
    );
  }
  if (eq(['ژله']) || starts(['ژله'])) {
    return const ClusterVisual(
      icon: Icons.water_drop_outlined,
      tint: Color(0xFF26A69A),
    );
  }

  // --- Oils ---
  if (has(['روغن', 'زیتون'])) {
    return const ClusterVisual(
      svgAsset: 'assets/icons/olives.svg',
      tint: Color(0xFF7A9B3E),
    );
  }

  // --- Dairy (photos only for true matches) ---
  if (eq(['شیر']) || starts(['شیر '])) {
    return const ClusterVisual(
      imageAsset: 'assets/milk.png',
      tint: Color(0xFF4BB4D7),
    );
  }
  if (eq(['ماست']) || starts(['ماست'])) {
    return const ClusterVisual(
      imageAsset: 'assets/yogurt.png',
      tint: Color(0xFF4BB4D7),
    );
  }
  if (eq(['پنیر']) || starts(['پنیر'])) {
    return const ClusterVisual(
      icon: Icons.egg_outlined,
      tint: Color(0xFFF5C518),
    );
  }
  if (eq(['کره']) || starts(['کره'])) {
    return const ClusterVisual(
      icon: Icons.bakery_dining_outlined,
      tint: Color(0xFFE0B85A),
    );
  }
  if (eq(['خامه']) || starts(['خامه'])) {
    return const ClusterVisual(
      icon: Icons.coffee_outlined,
      tint: Color(0xFFE6D6B0),
    );
  }
  if (eq(['کشک']) || starts(['کشک'])) {
    return const ClusterVisual(
      icon: Icons.liquor_outlined,
      tint: Color(0xFFC9A96E),
    );
  }
  if (eq(['بستنی']) || starts(['بستنی'])) {
    return const ClusterVisual(
      icon: Icons.icecream_outlined,
      tint: Color(0xFFEC407A),
    );
  }
  if (eq(['کرم صبحانه']) || starts(['کرم صبحانه'])) {
    return const ClusterVisual(
      icon: Icons.breakfast_dining_outlined,
      tint: Color(0xFFB07A4B),
    );
  }

  // --- Grains / starches (photo only for bread) ---
  if (eq(['نان']) || starts(['نان'])) {
    return const ClusterVisual(
      imageAsset: 'assets/barley_bread.png',
      tint: Color(0xFFC4A35A),
    );
  }
  if (has(['غلات'])) {
    return const ClusterVisual(
      icon: Icons.grain_outlined,
      tint: Color(0xFFC4A35A),
    );
  }
  if (eq(['برنج']) || starts(['برنج'])) {
    return const ClusterVisual(
      icon: Icons.rice_bowl_outlined,
      tint: Color(0xFFE0C880),
    );
  }
  if (has(['آرد', 'پودر سوخاری', 'پودر کتلت', 'خمیر'])) {
    return const ClusterVisual(
      icon: Icons.bakery_dining_outlined,
      tint: Color(0xFFD9B382),
    );
  }

  // --- Drinks ---
  if (has(['نوشیدنی', 'نوشابه', 'شربت'])) {
    return const ClusterVisual(
      svgAsset: 'assets/icons/bottle_2.svg',
      tint: Color(0xFF4BB4D7),
    );
  }
  if (has(['آبمیوه', 'آب میوه', 'آب لیمو', 'آب نارنج'])) {
    return const ClusterVisual(
      icon: Icons.local_drink_outlined,
      tint: Color(0xFFFFA726),
    );
  }
  if (eq(['دوغ']) || starts(['دوغ'])) {
    return const ClusterVisual(
      icon: Icons.liquor_outlined,
      tint: Color(0xFFB0C4DE),
    );
  }
  if (eq(['قهوه']) || starts(['قهوه'])) {
    return const ClusterVisual(
      icon: Icons.local_cafe_outlined,
      tint: Color(0xFF6D4C41),
    );
  }
  if (eq(['چای']) || starts(['چای'])) {
    return const ClusterVisual(
      icon: Icons.emoji_food_beverage_outlined,
      tint: Color(0xFF8D6E63),
    );
  }
  if (has(['هات چاکلت', 'ماشعیر', 'ماءالشعیر'])) {
    return const ClusterVisual(
      svgAsset: 'assets/icons/bottle_2.svg',
      tint: Color(0xFF8D6E63),
    );
  }

  // --- Sweet spreads ---
  if (has(['مربا', 'شیره', 'قند', 'شکر'])) {
    return const ClusterVisual(
      svgAsset: 'assets/icons/sugar.svg',
      tint: Color(0xFFF2506E),
    );
  }
  if (eq(['عسل']) || starts(['عسل'])) {
    return const ClusterVisual(
      icon: Icons.spa_outlined,
      tint: Color(0xFFFFB300),
    );
  }

  // --- Seasonings / condiments ---
  if (has(['نمک', 'ادویه', 'چاشنی', 'شور', 'سرکه'])) {
    return const ClusterVisual(
      svgAsset: 'assets/icons/salt.svg',
      tint: Color(0xFF4BB4D7),
    );
  }
  if (has(['رب گوجه', 'رب انار', 'سس'])) {
    return const ClusterVisual(
      icon: Icons.liquor_outlined,
      tint: Color(0xFFD32F2F),
    );
  }

  // --- Fruit / veg ---
  if (has(['کمپوت', 'ترشی', 'میوه خشک', 'سبزی خشک', 'سبزی'])) {
    return const ClusterVisual(
      svgAsset: 'assets/icons/apple.svg',
      tint: Color(0xFF018A08),
    );
  }
  if (has(['تخمه', 'آجیل'])) {
    return const ClusterVisual(
      icon: Icons.grain_outlined,
      tint: Color(0xFF8D6E63),
    );
  }

  // --- Meat / poultry / fish ---
  if (has(['گوشت', 'مرغ', 'جوجه', 'بیکن', 'استیک'])) {
    return const ClusterVisual(
      icon: Icons.kebab_dining_outlined,
      tint: Color(0xFFB71C1C),
    );
  }
  if (has(['ماهی', 'میگو', 'تن ماهی'])) {
    return const ClusterVisual(
      icon: Icons.set_meal_outlined,
      tint: Color(0xFF0277BD),
    );
  }
  if (has(['سوسیس', 'کالباس', 'ژامبون', 'گوشت فراوری'])) {
    return const ClusterVisual(
      icon: Icons.dining_outlined,
      tint: Color(0xFFC62828),
    );
  }

  // --- Meals / prepared / frozen ---
  if (has(['ماکاران', 'رشته', 'پاستا', 'ساندویچ', 'پیتزا', 'کوفته'])) {
    return const ClusterVisual(
      icon: Icons.dinner_dining_outlined,
      tint: Color(0xFFEF6C00),
    );
  }
  if (has(['سوپ'])) {
    return const ClusterVisual(
      icon: Icons.soup_kitchen_outlined,
      tint: Color(0xFFA1887F),
    );
  }
  if (has(['کنسرو'])) {
    return const ClusterVisual(
      icon: Icons.inventory_2_outlined,
      tint: Color(0xFF558B2F),
    );
  }
  if (has(['منجمد', 'غذا', 'وعده', 'آماده', 'نیمه آماده'])) {
    return const ClusterVisual(
      icon: Icons.dinner_dining_outlined,
      tint: Color(0xFF6D4C41),
    );
  }
  if (has(['سویا', 'پروتئین'])) {
    return const ClusterVisual(
      icon: Icons.fitness_center_outlined,
      tint: Color(0xFF2E7D32),
    );
  }

  // --- Snacks ---
  if (has(['چیپس', 'اسنک', 'پاپ کورن'])) {
    return const ClusterVisual(
      icon: Icons.fastfood_outlined,
      tint: Color(0xFFEF6C00),
    );
  }

  return const ClusterVisual(
    svgAsset: 'assets/icons/category.svg',
    tint: Color(0xFF018A08),
  );
}

class ClusterTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const ClusterTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final visual = visualForCluster(title);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Center(
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: visual.tint.withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: _buildGlyph(visual),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    color: Color(0xFF232A34),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    color: Color(0xFF018A08),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGlyph(ClusterVisual visual) {
    if (visual.imageAsset != null) {
      return Padding(
        padding: const EdgeInsets.all(8),
        child: Image.asset(visual.imageAsset!, fit: BoxFit.contain),
      );
    }
    if (visual.svgAsset != null) {
      return Padding(
        padding: const EdgeInsets.all(14),
        child: SvgPicture.asset(
          visual.svgAsset!,
          colorFilter: ColorFilter.mode(visual.tint, BlendMode.srcIn),
        ),
      );
    }
    return Icon(visual.icon ?? Icons.category_outlined, color: visual.tint, size: 28);
  }
}
