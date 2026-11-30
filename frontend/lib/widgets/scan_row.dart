import 'package:flutter/material.dart';
import '../models/herb_scan.dart';
import '../theme/app_colors.dart';

const _herbalSpecies = [
  'blumea balsamifera',
  'annona muricata',
  'hyptis capitata',
];
const _herbalNames = ['sambong', 'guyabano', 'sawansawan'];

/// True when the scan is one of the medicinal herbs the app recognizes.
bool isHerbalScan(HerbScan scan) {
  final latin = scan.latinName.toLowerCase();
  final name = scan.name.toLowerCase();
  return _herbalSpecies.any(latin.contains) || _herbalNames.any(name.contains);
}

class ScanRow extends StatelessWidget {
  final HerbScan scan;

  /// Small muted text under the plant name, e.g. the time of the scan.
  final String? meta;

  /// Makes the row tappable when provided.
  final VoidCallback? onTap;

  /// Draws the line under the row. Turn off for the last row in a card.
  final bool showDivider;

  const ScanRow({
    super.key,
    required this.scan,
    this.meta,
    this.onTap,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    final herbal = isHerbalScan(scan);
    final iconBg = herbal ? AppColors.bgSuccess : AppColors.bgWarning;
    final iconFg = herbal ? AppColors.textSuccess : AppColors.textWarning;
    final highConfidence = scan.confidence >= 90;
    final barColor = highConfidence ? AppColors.brand : AppColors.textWarning;

    // Fallback icon, used when a scan has no photo or the photo fails to load.
    final fallbackIcon = Icon(
      herbal ? Icons.eco : Icons.local_florist_outlined,
      size: 20,
      color: iconFg,
    );

    final content = Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: showDivider
            ? Border(bottom: BorderSide(color: AppColors.border))
            : null,
      ),
      child: Row(
        children: [
          // The actual leaf photo (or the icon if there is none).
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: 44,
              height: 44,
              color: iconBg,
              child: scan.imageUrl == null
                  ? fallbackIcon
                  : Image.network(
                      scan.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => fallbackIcon,
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  scan.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary),
                ),
                if (scan.latinName.isNotEmpty)
                  Text(
                    scan.latinName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                        color: AppColors.textSecondary),
                  ),
                if (meta != null)
                  Text(
                    meta!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: EdgeInsets.symmetric(
                horizontal: herbal ? 8 : 12, vertical: herbal ? 3 : 5),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              herbal ? 'Herbal' : 'Non-herbal',
              style: TextStyle(
                  fontSize: 11, fontWeight: FontWeight.w600, color: iconFg),
            ),
          ),

          // Confidence is shown for herbal scans only.
          if (herbal) ...[
            const SizedBox(width: 12),
            SizedBox(
              width: 64,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${scan.confidence}%',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: (scan.confidence.clamp(0, 100)) / 100,
                      minHeight: 5,
                      backgroundColor: AppColors.border,
                      valueColor: AlwaysStoppedAnimation<Color>(barColor),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );

    if (onTap == null) return content;

    return Material(
      color: Colors.transparent,
      child: InkWell(onTap: onTap, child: content),
    );
  }
}