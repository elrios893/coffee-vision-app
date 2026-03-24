import 'package:flutter/material.dart';
import '../models/disease_info.dart';

class DiseaseDetailScreen extends StatelessWidget {
  final String diseaseName;

  const DiseaseDetailScreen({super.key, required this.diseaseName});

  @override
  Widget build(BuildContext context) {
    final diseaseInfo = DiseaseInfo.getInfo(diseaseName);

    return Scaffold(
      appBar: AppBar(
        title: Text(diseaseInfo.name),
        backgroundColor: Colors.brown[700],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header con nombre científico
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.brown.shade700, Colors.brown.shade500],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    diseaseInfo.name,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    diseaseInfo.scientificName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontStyle: FontStyle.italic,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),

            // Descripción
            _buildSection(
              context,
              title: 'Descripción',
              icon: Icons.info_outline,
              color: Colors.blue,
              child: Text(
                diseaseInfo.description,
                style: const TextStyle(fontSize: 15, height: 1.5),
                textAlign: TextAlign.justify,
              ),
            ),

            // Síntomas
            _buildSection(
              context,
              title: 'Síntomas Característicos',
              icon: Icons.visibility,
              color: Colors.orange,
              child: Column(
                children: diseaseInfo.symptoms
                    .map((symptom) => _buildBulletPoint(symptom))
                    .toList(),
              ),
            ),

            // Condiciones favorables
            _buildSection(
              context,
              title: 'Condiciones que Favorecen la Enfermedad',
              icon: Icons.wb_cloudy,
              color: Colors.purple,
              child: Column(
                children: diseaseInfo.conditions
                    .map((condition) => _buildBulletPoint(condition))
                    .toList(),
              ),
            ),

            // Tratamiento químico
            if (diseaseInfo.chemicalTreatment.isNotEmpty)
              _buildSection(
                context,
                title: 'Tratamiento Químico',
                icon: Icons.local_hospital,
                color: Colors.red,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.warning_amber, color: Colors.red.shade700, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Advertencia: Usar equipo de protección personal. Respetar dosis y períodos de carencia.',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.red.shade900,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...diseaseInfo.chemicalTreatment
                        .map((treatment) => _buildBulletPoint(treatment))
                        .toList(),
                  ],
                ),
              ),

            // Prácticas culturales
            if (diseaseInfo.culturalPractices.isNotEmpty)
              _buildSection(
                context,
                title: 'Prácticas Culturales Recomendadas',
                icon: Icons.agriculture,
                color: Colors.green,
                child: Column(
                  children: diseaseInfo.culturalPractices
                      .map((practice) => _buildBulletPoint(practice))
                      .toList(),
                ),
              ),

            // Prevención
            if (diseaseInfo.prevention.isNotEmpty)
              _buildSection(
                context,
                title: 'Medidas Preventivas',
                icon: Icons.shield,
                color: Colors.teal,
                child: Column(
                  children: diseaseInfo.prevention
                      .map((measure) => _buildBulletPoint(measure))
                      .toList(),
                ),
              ),

            // Referencias bibliográficas
            _buildSection(
              context,
              title: 'Referencias Bibliográficas',
              icon: Icons.library_books,
              color: Colors.indigo,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: diseaseInfo.references.asMap().entries.map((entry) {
                  final index = entry.key + 1;
                  final ref = entry.value;
                  return _buildReference(index, ref);
                }).toList(),
              ),
            ),

            // Disclaimer
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.amber.shade300),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.lightbulb_outline, color: Colors.amber.shade900, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Nota Importante: Esta información es una guía general. Para un diagnóstico preciso y plan de manejo específico, consulte con un ingeniero agrónomo especializado en café.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.amber.shade900,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required Widget child,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade300,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color.fromRGBO(255, 255, 255, 1),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ],
      ),
    );
  }

  Widget _buildBulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 6),
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: Colors.brown.shade600,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReference(int index, Reference ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '[$index] ${ref.authors} (${ref.year})',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            ref.title,
            style: const TextStyle(
              fontSize: 13,
              fontStyle: FontStyle.italic,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            ref.source,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade700,
              height: 1.4,
            ),
          ),
          if (ref.doi != null) ...[
            const SizedBox(height: 4),
            Text(
              'DOI: ${ref.doi}',
              style: TextStyle(
                fontSize: 11,
                color: Colors.blue.shade700,
                height: 1.4,
              ),
            ),
          ],
          if (ref.url != null) ...[
            const SizedBox(height: 4),
            Text(
              'URL: ${ref.url}',
              style: TextStyle(
                fontSize: 11,
                color: Colors.blue.shade700,
                height: 1.4,
              ),
            ),
          ],
          if (ref.isbn != null) ...[
            const SizedBox(height: 4),
            Text(
              'ISBN: ${ref.isbn}',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey.shade700,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
