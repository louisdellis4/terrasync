import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../config/theme.dart';
import '../models/models.dart';

// ══════════════════════════════════════════
// WIDGETS RÉUTILISABLES — TerraSync v3
// ══════════════════════════════════════════

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool primary, gold, ghost, full, disabled, danger;
  final IconData? icon;

  const AppButton({super.key, required this.label, this.onPressed, this.primary = false, this.gold = false, this.ghost = false, this.full = false, this.disabled = false, this.danger = false, this.icon});

  @override
  Widget build(BuildContext context) {
    Color bg, fg;
    Border? border;
    List<BoxShadow>? shadow;

    if (danger) {
      bg = AppColors.error;
      fg = AppColors.white;
    } else if (gold) {
      bg = AppColors.gold;
      fg = AppColors.white;
      shadow = [BoxShadow(color: AppColors.gold.withValues(alpha: 0.35), blurRadius: 16, offset: const Offset(0, 4))];
    } else if (primary) {
      bg = AppColors.green;
      fg = AppColors.white;
    } else if (ghost) {
      bg = Colors.white.withValues(alpha: 0.06);
      fg = AppColors.white;
      border = Border.all(color: Colors.white.withValues(alpha: 0.18), width: 1.5);
    } else {
      bg = AppColors.card;
      fg = AppColors.text;
      border = Border.all(color: AppColors.border, width: 1.5);
    }

    return GestureDetector(
      onTap: disabled ? null : onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: full ? double.infinity : null,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14), border: border, boxShadow: shadow),
        child: Opacity(
          opacity: disabled ? 0.35 : 1,
          child: Row(
            mainAxisSize: full ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[Icon(icon, size: 18, color: fg), const SizedBox(width: 8)],
              Text(label, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: fg)),
            ],
          ),
        ),
      ),
    );
  }
}

class AppCard extends StatelessWidget {
  final Widget child;
  final bool selected;
  final VoidCallback? onTap;
  final EdgeInsets? padding;
  final Color? bg;

  const AppCard({super.key, required this.child, this.selected = false, this.onTap, this.padding, this.bg});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 14),
        padding: padding ?? const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: bg ?? (selected ? AppColors.greenAccent.withValues(alpha: 0.04) : AppColors.card),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: selected ? AppColors.greenAccent : AppColors.borderLight, width: selected ? 2 : 1.5),
          boxShadow: [BoxShadow(color: AppColors.green.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: child,
      ),
    );
  }
}

class AppTag extends StatelessWidget {
  final String label;
  final Color? bg, color;

  const AppTag(this.label, {super.key, this.bg, this.color});
  factory AppTag.live(String l) => AppTag(l, bg: AppColors.greenAccent.withValues(alpha: 0.12), color: AppColors.greenAccent);
  factory AppTag.gold(String l) => AppTag(l, bg: AppColors.goldLight, color: AppColors.goldDark);
  factory AppTag.warn(String l) => AppTag(l, bg: AppColors.warningBg, color: AppColors.warning);
  factory AppTag.error(String l) => AppTag(l, bg: AppColors.errorBg, color: AppColors.error);
  factory AppTag.status(String status) {
    switch (status) {
      case 'in_progress': return AppTag.warn(status == 'in_progress' ? 'En cours' : status);
      case 'completed': return AppTag.live('Terminé');
      default: return AppTag('Nouveau', bg: AppColors.borderLight, color: AppColors.muted);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
      decoration: BoxDecoration(color: bg ?? AppColors.greenPale, borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color ?? AppColors.greenMid, letterSpacing: 0.3)),
    );
  }
}

class AppDataRow extends StatelessWidget {
  final String label, value;
  const AppDataRow({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(child: Text(label, style: const TextStyle(fontSize: 14, color: AppColors.muted))),
          const SizedBox(width: 12),
          Flexible(child: Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600), textAlign: TextAlign.right)),
        ],
      ),
    );
  }
}

class StatBox extends StatelessWidget {
  final String label, value;
  final String? emoji;

  const StatBox({super.key, required this.label, required this.value, this.emoji});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.greenAccent.withValues(alpha: 0.07), borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${emoji ?? ''} $label'.trim(), style: const TextStyle(fontSize: 11, color: AppColors.muted, letterSpacing: 0.3)),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.green)),
          ],
        ),
      ),
    );
  }
}

class StatCounter extends StatelessWidget {
  final String label, value;
  final String? icon;
  final Color? color;

  const StatCounter({super.key, required this.label, required this.value, this.icon, this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.borderLight, width: 1.5)),
        child: Column(
          children: [
            if (icon != null) Text(icon!, style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 4),
            Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color ?? AppColors.green)),
            Text(label, style: const TextStyle(fontSize: 11, color: AppColors.muted), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class AppCheck extends StatelessWidget {
  final bool checked;
  final bool radio;
  const AppCheck({super.key, required this.checked, this.radio = false});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 24, height: 24,
      decoration: BoxDecoration(
        color: checked ? AppColors.greenAccent : Colors.transparent,
        borderRadius: BorderRadius.circular(radio ? 12 : 7),
        border: Border.all(color: checked ? AppColors.greenAccent : AppColors.border, width: 2),
      ),
      child: checked
          ? Center(child: radio
              ? Container(width: 10, height: 10, decoration: const BoxDecoration(color: AppColors.white, shape: BoxShape.circle))
              : const Icon(Icons.check, size: 16, color: AppColors.white))
          : null,
    );
  }
}

class SelectionTile extends StatelessWidget {
  final String title;
  final String? subtitle, emoji;
  final bool selected, radio;
  final VoidCallback onTap;

  const SelectionTile({super.key, required this.title, this.subtitle, this.emoji, required this.selected, this.radio = false, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? AppColors.greenAccent.withValues(alpha: 0.05) : AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? AppColors.greenAccent : AppColors.borderLight, width: 2),
        ),
        child: Row(
          children: [
            if (emoji != null) ...[Text(emoji!, style: const TextStyle(fontSize: 24)), const SizedBox(width: 14)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                  if (subtitle != null) Padding(padding: const EdgeInsets.only(top: 2), child: Text(subtitle!, style: const TextStyle(fontSize: 12, color: AppColors.muted))),
                ],
              ),
            ),
            const SizedBox(width: 12),
            AppCheck(checked: selected, radio: radio),
          ],
        ),
      ),
    );
  }
}

class StepProgress extends StatelessWidget {
  final int current, total;
  final String? stepName;

  const StepProgress({super.key, required this.current, required this.total, this.stepName});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(value: current / total, minHeight: 5, backgroundColor: AppColors.borderLight, valueColor: const AlwaysStoppedAnimation(AppColors.greenAccent)),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (stepName != null) Expanded(child: Text(stepName!, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.green), overflow: TextOverflow.ellipsis)),
              Text('Étape $current / $total', style: const TextStyle(fontSize: 12, color: AppColors.muted, fontWeight: FontWeight.w500)),
            ],
          ),
        ],
      ),
    );
  }
}

class BottomNav extends StatelessWidget {
  final VoidCallback? onBack, onNext;
  final String backLabel, nextLabel;
  final bool disabled, loading;
  final String? loadingLabel;

  const BottomNav({super.key, this.onBack, this.onNext, this.backLabel = '◂ Retour', this.nextLabel = 'Continuer ▸', this.disabled = false, this.loading = false, this.loadingLabel});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(20, 12, 20, MediaQuery.of(context).padding.bottom + 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [AppColors.bg.withValues(alpha: 0), AppColors.bg], stops: const [0, 0.3]),
      ),
      child: Row(
        children: [
          if (onBack != null) ...[AppButton(label: backLabel, onPressed: onBack), const SizedBox(width: 12)],
          Expanded(
            child: loading
                ? Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(color: AppColors.greenPale, borderRadius: BorderRadius.circular(14)),
                    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(AppColors.greenAccent))),
                      const SizedBox(width: 10),
                      Text(loadingLabel ?? 'Chargement...', style: const TextStyle(fontSize: 14, color: AppColors.greenAccent, fontWeight: FontWeight.w600)),
                    ]),
                  )
                : AppButton(label: nextLabel, primary: true, full: true, disabled: disabled, onPressed: onNext),
          ),
        ],
      ),
    );
  }
}

class ApiStatusBadge extends StatelessWidget {
  final ApiStatus status;
  final String okLabel, errLabel, loadLabel;

  const ApiStatusBadge({super.key, required this.status, this.okLabel = 'Données réelles', this.errLabel = 'Estimées', this.loadLabel = 'Chargement...'});

  @override
  Widget build(BuildContext context) {
    Color dotColor;
    String text;
    switch (status) {
      case ApiStatus.ok: dotColor = const Color(0xFF4CAF50); text = okLabel; break;
      case ApiStatus.loading: dotColor = AppColors.warning; text = loadLabel; break;
      default: dotColor = AppColors.error; text = errLabel;
    }
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 7, height: 7, decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle)),
      const SizedBox(width: 5),
      Text(text, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: dotColor, letterSpacing: 0.3)),
    ]);
  }
}

class SectionLabel extends StatelessWidget {
  final String text;
  const SectionLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(text, style: AppTheme.sectionLabel),
    );
  }
}

class InfoBox extends StatelessWidget {
  final String text;
  final bool warning;
  const InfoBox(this.text, {super.key, this.warning = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: warning ? AppColors.warningBg : AppColors.greenPale, borderRadius: BorderRadius.circular(14)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('ℹ️', style: TextStyle(fontSize: 14)),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 13, color: AppColors.muted, height: 1.55))),
      ]),
    );
  }
}

// ── Parcelle card ──
class ParcelCard extends StatelessWidget {
  final Parcel parcel;
  final VoidCallback onTap;
  final bool compact;

  const ParcelCard({super.key, required this.parcel, required this.onTap, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final statusColors = {
      'new': (AppColors.muted, AppColors.borderLight),
      'in_progress': (AppColors.warning, AppColors.warningBg),
      'completed': (AppColors.greenAccent, AppColors.greenPale),
    };
    final (statusColor, statusBg) = statusColors[parcel.status] ?? (AppColors.muted, AppColors.borderLight);

    if (compact) {
      return GestureDetector(
        onTap: onTap,
        child: Container(
          width: 160,
          margin: const EdgeInsets.only(right: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.borderLight, width: 1.5), boxShadow: [BoxShadow(color: AppColors.green.withValues(alpha: 0.04), blurRadius: 6, offset: const Offset(0, 2))]),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('🌾', style: TextStyle(fontSize: 28)),
              const SizedBox(height: 8),
              Text(parcel.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
              Text('${parcel.areaHa.toStringAsFixed(1)} ha', style: const TextStyle(fontSize: 12, color: AppColors.muted)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: statusBg, borderRadius: BorderRadius.circular(8)),
                child: Text(parcel.statusLabel, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: statusColor)),
              ),
            ],
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.borderLight, width: 1.5), boxShadow: [BoxShadow(color: AppColors.green.withValues(alpha: 0.04), blurRadius: 6, offset: const Offset(0, 2))]),
        child: Row(
          children: [
            Container(
              width: 52, height: 52,
              decoration: BoxDecoration(color: AppColors.greenPale, borderRadius: BorderRadius.circular(14)),
              child: const Center(child: Text('🌾', style: TextStyle(fontSize: 26))),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(parcel.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                  Text('${parcel.areaHa.toStringAsFixed(1)} ha · ${parcel.locationName.isNotEmpty ? parcel.locationName : parcel.coords}', style: const TextStyle(fontSize: 12, color: AppColors.muted), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: statusBg, borderRadius: BorderRadius.circular(8)),
                    child: Text(parcel.statusLabel, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: statusColor)),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.muted, size: 20),
          ],
        ),
      ),
    );
  }
}

// ── Diagnostic card ──
class DiagnosticCard extends StatelessWidget {
  final DiagnosticSummary diag;
  final VoidCallback onTap;

  const DiagnosticCard({super.key, required this.diag, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isComplete = diag.status == 'completed';
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.borderLight, width: 1.5)),
        child: Row(
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(color: isComplete ? AppColors.greenPale : AppColors.warningBg, shape: BoxShape.circle),
              child: Center(child: Text(isComplete ? '✅' : '🔄', style: const TextStyle(fontSize: 18))),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(isComplete ? 'Diagnostic terminé' : 'En cours...', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  Text('Scénario : ${diag.scenarioId ?? '—'} · ${_formatDate(diag.createdAt)}', style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.muted, size: 18),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime d) => '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
}

// ── Activity tile ──
class ActivityTile extends StatelessWidget {
  final Activity activity;
  final String lang;

  const ActivityTile({super.key, required this.activity, this.lang = 'fr'});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.borderLight, width: 1.5)),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(color: AppColors.greenPale, borderRadius: BorderRadius.circular(10)),
            child: Center(child: Text(activity.icon, style: const TextStyle(fontSize: 18))),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(activity.message(lang), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
              Text(activity.relativeTime, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
            ],
          )),
        ],
      ),
    );
  }
}

// ── Empty state ──
class EmptyState extends StatelessWidget {
  final String emoji, message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyState({super.key, required this.emoji, required this.message, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 56)),
            const SizedBox(height: 16),
            Text(message, style: const TextStyle(fontSize: 16, color: AppColors.muted, height: 1.5), textAlign: TextAlign.center),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 24),
              AppButton(label: actionLabel!, primary: true, onPressed: onAction),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Shimmer placeholder ──
class ShimmerCard extends StatelessWidget {
  final double height;
  const ShimmerCard({super.key, this.height = 100});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Shimmer.fromColors(
        baseColor: AppColors.borderLight,
        highlightColor: AppColors.card,
        child: Container(height: height, decoration: BoxDecoration(color: AppColors.borderLight, borderRadius: BorderRadius.circular(18))),
      ),
    );
  }
}

// ── Avatar with initials ──
class UserAvatar extends StatelessWidget {
  final String initials;
  final double size;

  const UserAvatar({super.key, required this.initials, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(color: AppColors.greenMid, shape: BoxShape.circle),
      child: Center(child: Text(initials, style: TextStyle(color: AppColors.white, fontWeight: FontWeight.w700, fontSize: size * 0.35))),
    );
  }
}

// ── Env data cards (shared between ParcelDetail and Step1) ──
class EnvDataCards extends StatelessWidget {
  final EnvData env;
  final ApiStatus climateStatus, soilStatus, topoStatus;
  final String lang;

  const EnvDataCards({super.key, required this.env, required this.climateStatus, required this.soilStatus, required this.topoStatus, this.lang = 'fr'});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (env.climate != null)
          AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('🌡️ Données climatiques', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              ApiStatusBadge(status: climateStatus),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              StatBox(label: 'Température', value: env.climate!.temp),
              const SizedBox(width: 10),
              StatBox(emoji: '💧', label: 'Humidité', value: env.climate!.humidity),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              StatBox(emoji: '🌬️', label: 'Vent', value: env.climate!.wind),
              const SizedBox(width: 10),
              StatBox(emoji: '☁️', label: 'Conditions', value: env.climate!.weather),
            ]),
          ])),
        if (env.soil != null)
          AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('🧱 Caractéristiques du sol', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              ApiStatusBadge(status: soilStatus),
            ]),
            const SizedBox(height: 8),
            AppDataRow(label: 'Texture', value: env.soil!.texture),
            AppDataRow(label: 'Argile', value: env.soil!.clay),
            AppDataRow(label: 'Carbone org.', value: env.soil!.soc),
            AppDataRow(label: 'pH', value: env.soil!.ph),
          ])),
        if (env.topo != null)
          AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('⛰️ Topographie', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              ApiStatusBadge(status: topoStatus),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              StatBox(emoji: '📐', label: 'Pente', value: env.topo!.slope),
              const SizedBox(width: 10),
              StatBox(emoji: '🏔️', label: 'Altitude', value: env.topo!.elev),
              const SizedBox(width: 10),
              StatBox(emoji: '🧭', label: 'Exposition', value: env.topo!.aspect),
            ]),
          ])),
      ],
    );
  }
}

// ── Map pin marker ──
class PinMarker extends StatelessWidget {
  const PinMarker({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30, height: 40, alignment: Alignment.topCenter,
      child: Container(
        width: 30, height: 30,
        decoration: BoxDecoration(
          color: const Color(0xFFE74C3C),
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(15), topRight: Radius.circular(15), bottomRight: Radius.circular(15)),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 4, offset: const Offset(0, 2))],
        ),
        child: const Center(child: CircleAvatar(radius: 5, backgroundColor: Colors.white)),
      ),
    );
  }
}
