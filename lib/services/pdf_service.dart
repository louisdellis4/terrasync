import 'package:flutter/foundation.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/models.dart';
import '../models/app_data.dart';

/// ══════════════════════════════════════════
/// SERVICE PDF — Export rapport agroforestier
/// ══════════════════════════════════════════
class PdfService {
  // Palette
  static const _darkGreen = PdfColor.fromInt(0xFF1B3A2D);
  static const _midGreen = PdfColor.fromInt(0xFF2D6A4F);
  static const _accentGreen = PdfColor.fromInt(0xFF4A9B6A);
  static const _paleGreen = PdfColor.fromInt(0xFFEAF4EE);
  static const _pale2 = PdfColor.fromInt(0xFFF0F7F3);
  static const _surface = PdfColor.fromInt(0xFFF8F9FA);
  static const _border = PdfColor.fromInt(0xFFDDE8E2);
  static const _textDark = PdfColor.fromInt(0xFF1A2E1E);
  static const _textMuted = PdfColors.grey600;

  static Future<void> generateAndShare(Project project, String lang) async {
    try {
      final fr = lang == 'fr';
      final sc = AppData.getScenario(project.scenarioId);
      final pdf = pw.Document(title: 'TerraSync - ${project.locationName}');

      // Polices Montserrat (Google Fonts — requiert internet)
      final bold = await PdfGoogleFonts.montserratBold();
      final semiBold = await PdfGoogleFonts.montserratMedium();
      final reg = await PdfGoogleFonts.montserratRegular();
      final light = await PdfGoogleFonts.montserratLight();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.fromLTRB(40, 0, 40, 60),
          header: (_) => _header(fr, project, bold, reg),
          footer: (ctx) => _footer(fr, ctx, reg),
          build: (ctx) => [
            pw.SizedBox(height: 24),
            _secTitle(fr ? 'Informations parcelle' : 'Parcel Information', bold),
            pw.SizedBox(height: 8),
            _parcelCard(project, fr, semiBold, reg, light),
            pw.SizedBox(height: 20),
            if (project.envData != null) ...[
              _secTitle(fr ? 'Donnees environnementales' : 'Environmental Data', bold),
              pw.SizedBox(height: 8),
              _envGrid(project, fr, semiBold, reg, light),
              pw.SizedBox(height: 20),
            ],
            _secTitle(fr ? 'Scenario selectionne' : 'Selected Scenario', bold),
            pw.SizedBox(height: 8),
            _scenarioCard(sc, fr, bold, semiBold, reg, light),
            pw.SizedBox(height: 20),
            _secTitle(fr ? 'Benefices attendus' : 'Expected Benefits', bold),
            pw.SizedBox(height: 8),
            _benefitsList(sc, fr, semiBold, reg, light),
            pw.SizedBox(height: 20),
            _secTitle(fr ? 'Impacts estimes' : 'Estimated Impacts', bold),
            pw.SizedBox(height: 8),
            _impactsGrid(fr, bold, semiBold, reg),
          ],
        ),
      );

      await Printing.sharePdf(
        bytes: await pdf.save(),
        filename: 'TerraSync-${project.locationName.replaceAll(' ', '_')}.pdf',
      );
    } catch (e) {
      debugPrint('PdfService error: $e');
      rethrow;
    }
  }

  // ── Bandeau header ──────────────────────────────────────
  static pw.Widget _header(
      bool fr, Project project, pw.Font bold, pw.Font reg) {
    final now = DateTime.now();
    final dateStr =
        '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
    return pw.Container(
      color: _darkGreen,
      padding: const pw.EdgeInsets.symmetric(horizontal: 40, vertical: 18),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Row(
            children: [
              pw.Container(
                width: 30,
                height: 30,
                decoration: const pw.BoxDecoration(
                  color: _accentGreen,
                  borderRadius: pw.BorderRadius.all(pw.Radius.circular(6)),
                ),
                child: pw.Center(
                  child: pw.Text('T',
                      style: pw.TextStyle(
                          font: bold, fontSize: 17, color: PdfColors.white)),
                ),
              ),
              pw.SizedBox(width: 10),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('TerraSync',
                      style: pw.TextStyle(
                          font: bold, fontSize: 18, color: PdfColors.white)),
                  pw.Text(
                    fr ? 'Rapport Agroforestier' : 'Agroforestry Report',
                    style: pw.TextStyle(
                        font: reg,
                        fontSize: 8,
                        color: const PdfColor.fromInt(0xFFADCDBD)),
                  ),
                ],
              ),
            ],
          ),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text(
                project.locationName.isNotEmpty
                    ? project.locationName
                    : project.coords,
                style: pw.TextStyle(
                    font: bold, fontSize: 10, color: PdfColors.white),
              ),
              pw.SizedBox(height: 2),
              pw.Text(dateStr,
                  style: pw.TextStyle(
                      font: reg,
                      fontSize: 8,
                      color: const PdfColor.fromInt(0xFFADCDBD))),
            ],
          ),
        ],
      ),
    );
  }

  // ── Pied de page ────────────────────────────────────────
  static pw.Widget _footer(bool fr, pw.Context ctx, pw.Font reg) {
    return pw.Container(
      decoration: const pw.BoxDecoration(
        border: pw.Border(top: pw.BorderSide(color: _border, width: 0.5)),
      ),
      padding: const pw.EdgeInsets.only(top: 6),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            fr
                ? 'TerraSync v3.0 - MakeItAgri Saison 8 - Donnees indicatives'
                : 'TerraSync v3.0 - MakeItAgri Season 8 - Indicative data',
            style: pw.TextStyle(font: reg, fontSize: 7.5, color: _textMuted),
          ),
          pw.Text(
            '${ctx.pageNumber} / ${ctx.pagesCount}',
            style: pw.TextStyle(font: reg, fontSize: 7.5, color: _textMuted),
          ),
        ],
      ),
    );
  }

  // ── Titre de section ────────────────────────────────────
  static pw.Widget _secTitle(String text, pw.Font bold) => pw.Row(
        children: [
          pw.Container(width: 4, height: 16, color: _accentGreen),
          pw.SizedBox(width: 8),
          pw.Text(text,
              style: pw.TextStyle(
                  font: bold, fontSize: 12, color: _darkGreen)),
        ],
      );

  // ── Carte parcelle ──────────────────────────────────────
  static pw.Widget _parcelCard(Project project, bool fr,
      pw.Font semiBold, pw.Font reg, pw.Font light) {
    return pw.Container(
      decoration: pw.BoxDecoration(
        color: _surface,
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(10)),
        border: pw.Border.all(color: _border, width: 0.8),
      ),
      child: pw.Row(
        children: [
          pw.Expanded(
            child: _tileCell(
              fr ? 'Localisation' : 'Location',
              project.locationName.isNotEmpty ? project.locationName : project.coords,
              semiBold, light,
            ),
          ),
          pw.Container(width: 0.8, height: 56, color: _border),
          pw.Expanded(
            child: _tileCell(
              fr ? 'Coordonnees' : 'Coordinates',
              project.coords,
              semiBold, light,
            ),
          ),
          pw.Container(width: 0.8, height: 56, color: _border),
          pw.Expanded(
            child: _tileCell(
              fr ? 'Surface' : 'Area',
              '${project.farmSize} ha',
              semiBold, light,
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _tileCell(
      String label, String value, pw.Font semiBold, pw.Font light) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(label,
              style:
                  pw.TextStyle(font: light, fontSize: 8, color: _textMuted)),
          pw.SizedBox(height: 4),
          pw.Text(value,
              style: pw.TextStyle(
                  font: semiBold, fontSize: 11, color: _textDark)),
        ],
      ),
    );
  }

  // ── Grille données environnementales ────────────────────
  static pw.Widget _envGrid(Project project, bool fr,
      pw.Font semiBold, pw.Font reg, pw.Font light) {
    final env = project.envData!;
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          child: _envCard(fr ? 'Climat' : 'Climate', [
            if (env.climate != null) ...[
              _envRow(fr ? 'Temperature' : 'Temperature',
                  env.climate!.temp, reg, light),
              _envRow(fr ? 'Humidite' : 'Humidity',
                  env.climate!.humidity, reg, light),
              _envRow('Vent / Wind', env.climate!.wind, reg, light),
            ],
          ], semiBold),
        ),
        pw.SizedBox(width: 8),
        pw.Expanded(
          child: _envCard(fr ? 'Sol' : 'Soil', [
            if (env.soil != null) ...[
              _envRow(fr ? 'Texture' : 'Texture',
                  env.soil!.texture, reg, light),
              _envRow('pH', env.soil!.ph, reg, light),
              _envRow(fr ? 'Carbone org.' : 'Organic C',
                  env.soil!.soc, reg, light),
            ],
          ], semiBold),
        ),
        pw.SizedBox(width: 8),
        pw.Expanded(
          child: _envCard(fr ? 'Topographie' : 'Topography', [
            if (env.topo != null) ...[
              _envRow(fr ? 'Altitude' : 'Elevation',
                  env.topo!.elev, reg, light),
              _envRow(fr ? 'Pente' : 'Slope',
                  env.topo!.slope, reg, light),
            ],
          ], semiBold),
        ),
      ],
    );
  }

  static pw.Widget _envCard(
      String title, List<pw.Widget> rows, pw.Font semiBold) {
    return pw.Column(
      children: [
        pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: const pw.BoxDecoration(
            color: _midGreen,
            borderRadius: pw.BorderRadius.only(
              topLeft: pw.Radius.circular(8),
              topRight: pw.Radius.circular(8),
            ),
          ),
          child: pw.Text(title,
              style: pw.TextStyle(
                  font: semiBold, fontSize: 9, color: PdfColors.white)),
        ),
        pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.all(10),
          decoration: pw.BoxDecoration(
            color: _pale2,
            border: pw.Border.all(color: _border, width: 0.8),
            borderRadius: const pw.BorderRadius.only(
              bottomLeft: pw.Radius.circular(8),
              bottomRight: pw.Radius.circular(8),
            ),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: rows.isEmpty
                ? [
                    pw.Text('-',
                        style: const pw.TextStyle(fontSize: 9, color: _textMuted))
                  ]
                : rows,
          ),
        ),
      ],
    );
  }

  static pw.Widget _envRow(
      String label, String value, pw.Font reg, pw.Font light) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 5),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label,
              style: pw.TextStyle(font: light, fontSize: 8.5, color: _textMuted)),
          pw.Text(_sanitize(value),
              style: pw.TextStyle(
                  font: reg, fontSize: 8.5, color: _textDark)),
        ],
      ),
    );
  }

  // ── Carte scénario ──────────────────────────────────────
  static pw.Widget _scenarioCard(dynamic sc, bool fr, pw.Font bold,
      pw.Font semiBold, pw.Font reg, pw.Font light) {
    final l = fr ? 'fr' : 'en';
    return pw.Container(
      decoration: pw.BoxDecoration(
        color: _paleGreen,
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(10)),
        border: pw.Border.all(color: _accentGreen, width: 1),
      ),
      padding: const pw.EdgeInsets.all(16),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Expanded(
                child: pw.Text(sc.name(l),
                    style: pw.TextStyle(
                        font: bold, fontSize: 12, color: _darkGreen)),
              ),
              pw.SizedBox(width: 8),
              pw.Container(
                padding:
                    const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: const pw.BoxDecoration(
                  color: _accentGreen,
                  borderRadius: pw.BorderRadius.all(pw.Radius.circular(20)),
                ),
                child: pw.Text(sc.type(l),
                    style: pw.TextStyle(
                        font: semiBold, fontSize: 8, color: PdfColors.white)),
              ),
            ],
          ),
          pw.SizedBox(height: 10),
          pw.Container(height: 0.8, color: _border),
          pw.SizedBox(height: 10),
          pw.Row(
            children: [
              pw.Expanded(
                child: _scenField(
                    fr ? 'Especes' : 'Species', sc.species(l), semiBold, light),
              ),
              pw.Expanded(
                child: _scenField(
                    fr ? 'Densite' : 'Density', sc.density(l), semiBold, light),
              ),
              pw.Expanded(
                child: _scenField(
                    fr ? 'Espacement' : 'Spacing', sc.spacing, semiBold, light),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _scenField(
      String label, String value, pw.Font semiBold, pw.Font light) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(label,
            style: pw.TextStyle(font: light, fontSize: 8, color: _textMuted)),
        pw.SizedBox(height: 3),
        pw.Text(_sanitize(value),
            style:
                pw.TextStyle(font: semiBold, fontSize: 10, color: _textDark)),
      ],
    );
  }

  // ── Bénéfices ───────────────────────────────────────────
  static pw.Widget _benefitsList(dynamic sc, bool fr,
      pw.Font semiBold, pw.Font reg, pw.Font light) {
    final benefits = (sc.benefits(fr ? 'fr' : 'en') as List<String>)
        .map(_sanitize)
        .toList();
    final half = (benefits.length / 2).ceil();
    final col1 = benefits.sublist(0, half);
    final col2 = benefits.sublist(half);

    return pw.Container(
      decoration: pw.BoxDecoration(
        color: _surface,
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(10)),
        border: pw.Border.all(color: _border, width: 0.8),
      ),
      padding: const pw.EdgeInsets.all(14),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: col1.map((b) => _benefitRow(b, reg)).toList(),
          )),
          pw.SizedBox(width: 16),
          pw.Expanded(child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: col2.map((b) => _benefitRow(b, reg)).toList(),
          )),
        ],
      ),
    );
  }

  static pw.Widget _benefitRow(String text, pw.Font reg) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 6),
        child: pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Container(
              margin: const pw.EdgeInsets.only(top: 3.5),
              width: 5,
              height: 5,
              decoration: const pw.BoxDecoration(
                color: _accentGreen,
                shape: pw.BoxShape.circle,
              ),
            ),
            pw.SizedBox(width: 6),
            pw.Expanded(
              child: pw.Text(text,
                  style: pw.TextStyle(font: reg, fontSize: 9.5, color: _textDark)),
            ),
          ],
        ),
      );

  // ── Grille impacts ──────────────────────────────────────
  static pw.Widget _impactsGrid(
      bool fr, pw.Font bold, pw.Font semiBold, pw.Font reg) {
    final items = [
      _Impact(
        fr ? 'Sequestration carbone' : 'Carbon sequestration',
        '0.5 - 1.5 tCO2/ha/an',
        '+',
      ),
      _Impact(
        fr ? 'Impact rendement' : 'Yield impact',
        '-5 a +10 %',
        '~',
      ),
      _Impact(
        fr ? 'Biodiversite' : 'Biodiversity',
        '+30 a +50 %',
        '+',
      ),
      _Impact(
        fr ? 'Densite arbres' : 'Tree density',
        '50 arbres/ha',
        '=',
      ),
    ];
    return pw.Column(
      children: [
        pw.Row(
          children: [
            pw.Expanded(child: _impactCell(items[0], bold, semiBold)),
            pw.SizedBox(width: 10),
            pw.Expanded(child: _impactCell(items[1], bold, semiBold)),
          ],
        ),
        pw.SizedBox(height: 10),
        pw.Row(
          children: [
            pw.Expanded(child: _impactCell(items[2], bold, semiBold)),
            pw.SizedBox(width: 10),
            pw.Expanded(child: _impactCell(items[3], bold, semiBold)),
          ],
        ),
      ],
    );
  }

  static pw.Widget _impactCell(
      _Impact item, pw.Font bold, pw.Font semiBold) {
    return pw.Container(
      decoration: pw.BoxDecoration(
        color: _pale2,
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(10)),
        border: pw.Border.all(color: _border, width: 0.8),
      ),
      padding: const pw.EdgeInsets.all(12),
      child: pw.Row(
        children: [
          pw.Container(
            width: 30,
            height: 30,
            decoration: const pw.BoxDecoration(
              color: _accentGreen,
              shape: pw.BoxShape.circle,
            ),
            child: pw.Center(
              child: pw.Text(item.sign,
                  style: pw.TextStyle(
                      font: bold, fontSize: 14, color: PdfColors.white)),
            ),
          ),
          pw.SizedBox(width: 10),
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(item.label,
                    style: pw.TextStyle(
                        font: semiBold, fontSize: 8, color: _textMuted)),
                pw.SizedBox(height: 2),
                pw.Text(item.value,
                    style: pw.TextStyle(
                        font: bold, fontSize: 11, color: _darkGreen)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Utilitaire : retire les chars hors Latin-1 ──────────
  static String _sanitize(String s) => s.runes
      .map((r) {
        if (r == 0x2013 || r == 0x2014) return '-'; // tirets
        if (r == 0x2192) return '->'; // fleche
        if (r > 0xFF) return ''; // emojis et autres Unicode
        return String.fromCharCode(r);
      })
      .join()
      .trim();
}

class _Impact {
  final String label;
  final String value;
  final String sign;
  const _Impact(this.label, this.value, this.sign);
}
