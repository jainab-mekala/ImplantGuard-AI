import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../models/patient_model.dart';
import '../../models/implant_model.dart';
import '../../widgets/risk_chip.dart';
import '../../widgets/glass_container.dart';

class PatientDetailScreen extends ConsumerWidget {
  final String patientId;
  const PatientDetailScreen({super.key, required this.patientId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final patientAsync = ref.watch(patientProvider(patientId));
    final implantsAsync = ref.watch(implantsByPatientProvider(patientId));

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0D0720), Color(0xFF1A0D3A)],
          ),
        ),
        child: patientAsync.when(
          data: (patient) {
            if (patient == null) {
              return const Center(child: Text('Patient not found', style: TextStyle(color: Colors.white)));
            }
            return CustomScrollView(
              slivers: [
                _buildAppBar(context, ref, patient),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildPatientInfo(patient),
                        const SizedBox(height: 32),
                        _buildRiskFactors(patient),
                        const SizedBox(height: 32),
                        _buildImplantsSection(context, ref, implantsAsync),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFF00F0FF))),
          error: (e, _) => Center(child: Text('Error: $e', style: const TextStyle(color: Colors.red))),
        ),
      ),
    );
  }

  SliverAppBar _buildAppBar(BuildContext context, WidgetRef ref, Patient patient) {
    return SliverAppBar(
      expandedHeight: 180,
      pinned: true,
      stretch: true,
      backgroundColor: const Color(0xFF1A0D3A),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        onPressed: () => context.go('/patients'),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.add_circle_outline_rounded),
          onPressed: () => context.go('/implants/add?patientId=$patientId'),
          tooltip: 'Add Implant',
        ),
        IconButton(
          icon: const Icon(Icons.edit_note_rounded),
          onPressed: () {},
          tooltip: 'Edit Patient',
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [StretchMode.blurBackground],
        background: Stack(
          children: [
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 100,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, const Color(0xFF1A0D3A).withOpacity(0.5)],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      GlassContainer(
                        width: 64,
                        height: 64,
                        borderRadius: 32,
                        child: Center(
                          child: Text(
                            patient.firstName[0].toUpperCase(),
                            style: const TextStyle(
                              color: Color(0xFF00F0FF),
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'Outfit',
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              patient.fullName,
                              style: const TextStyle(
                                fontFamily: 'Outfit',
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: -0.5,
                              ),
                            ),
                            Text(
                              '${patient.age} yrs · ${patient.gender.name.toUpperCase()} · ID: ${patientId.substring(0, 8).toUpperCase()}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.white.withOpacity(0.5),
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPatientInfo(Patient patient) {
    return GlassContainer(
      padding: const EdgeInsets.all(24),
      opacity: 0.05,
      child: Column(
        children: [
          _InfoRow(label: 'Date of Birth',
              value: DateFormat('MMM d, yyyy').format(patient.dateOfBirth)),
          const Divider(height: 32),
          _InfoRow(label: 'Email', value: patient.email ?? 'Not provided'),
          const Divider(height: 32),
          _InfoRow(label: 'Phone', value: patient.phone ?? 'Not provided'),
          const Divider(height: 32),
          _InfoRow(label: 'Smoking Status',
              value: _smokingLabel(patient.smokingStatus),
              valueColor: patient.smokingStatus == SmokingStatus.currentSmoker
                  ? const Color(0xFFFF6B35)
                  : const Color(0xFF00FF9F)),
          if (patient.bmi != null) ...[
            const Divider(height: 32),
            _InfoRow(label: 'BMI', value: patient.bmi!.toStringAsFixed(1)),
          ],
        ],
      ),
    );
  }

  Widget _buildRiskFactors(Patient patient) {
    final factors = <String>[];
    if (patient.medicalConditions.isNotEmpty) factors.addAll(patient.medicalConditions);
    if (patient.hasPeriodontalHistory) factors.add('Periodontal History');
    if (patient.smokingStatus == SmokingStatus.currentSmoker) factors.add('Active Smoker');

    if (factors.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionLabel(text: 'Clinical Risk Factors'),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: factors.map((f) => RiskChip(label: f)).toList(),
        ),
      ],
    );
  }

  Widget _buildImplantsSection(
      BuildContext context, WidgetRef ref, AsyncValue<List<Implant>> implantsAsync) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const _SectionLabel(text: 'Implant Surveillance'),
            TextButton.icon(
              onPressed: () => context.go('/implants/add?patientId=$patientId'),
              icon: const Icon(Icons.add_rounded, size: 18, color: Color(0xFF00F0FF)),
              label: const Text('NEW IMPLANT', style: TextStyle(color: Color(0xFF00F0FF), fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1)),
            ),
          ],
        ),
        const SizedBox(height: 16),
        implantsAsync.when(
          data: (implants) {
            if (implants.isEmpty) {
              return GlassContainer(
                padding: const EdgeInsets.all(40),
                opacity: 0.03,
                child: Center(
                  child: Column(
                    children: [
                      Icon(Icons.hardware_rounded,
                          size: 48, color: Colors.white.withOpacity(0.05)),
                      const SizedBox(height: 16),
                      Text('No active implant surveillance',
                          style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 14)),
                    ],
                  ),
                ),
              );
            }
            return Column(
              children: implants.map((imp) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _ImplantListTile(
                  implant: imp,
                  onTap: () => context.go('/implants/${imp.id}'),
                  onAI: () => context.go('/ai-prediction/${imp.id}'),
                ),
              )).toList(),
            );
          },
          loading: () => const Center(
              child: CircularProgressIndicator(color: Color(0xFF00F0FF))),
          error: (e, _) => Text('Error: $e', style: const TextStyle(color: Colors.red)),
        ),
      ],
    );
  }

  String _smokingLabel(SmokingStatus status) {
    switch (status) {
      case SmokingStatus.nonSmoker: return 'Non-Smoker';
      case SmokingStatus.formerSmoker: return 'Former Smoker';
      case SmokingStatus.currentSmoker: return 'Current Smoker';
    }
  }
}

class _ImplantListTile extends StatelessWidget {
  final Implant implant;
  final VoidCallback onTap;
  final VoidCallback onAI;

  const _ImplantListTile({
    required this.implant,
    required this.onTap,
    required this.onAI,
  });

  Color get _statusColor {
    switch (implant.currentStatus) {
      case ImplantStatus.healthy: return const Color(0xFF00FF9F);
      case ImplantStatus.watchlist: return const Color(0xFFFFD700);
      case ImplantStatus.atRisk: return const Color(0xFFFF6B35);
      case ImplantStatus.critical: return const Color(0xFFFF4444);
      case ImplantStatus.failed: return const Color(0xFF888888);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: GlassContainer(
        padding: const EdgeInsets.all(18),
        opacity: 0.05,
        border: Border.all(color: _statusColor.withOpacity(0.2), width: 1),
        child: Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _statusColor,
                boxShadow: [
                  BoxShadow(color: _statusColor.withOpacity(0.5), blurRadius: 10),
                ],
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tooth #${implant.position.toothNumber} · ${implant.brand}',
                    style: const TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${implant.diameter}×${implant.length}mm · ${implant.monthsSincePlacement}mo post-op',
                    style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.4), fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${(implant.riskScore * 100).toStringAsFixed(0)}%',
                  style: TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: _statusColor,
                    letterSpacing: -0.5,
                  ),
                ),
                Text(
                  implant.statusLabel.toUpperCase(),
                  style: TextStyle(fontSize: 9, color: _statusColor, fontWeight: FontWeight.w800, letterSpacing: 1),
                ),
              ],
            ),
            const SizedBox(width: 16),
            GlassContainer(
              width: 40,
              height: 40,
              borderRadius: 12,
              opacity: 0.1,
              child: IconButton(
                icon: const Text('🧠', style: TextStyle(fontSize: 16)),
                onPressed: onAI,
                padding: EdgeInsets.zero,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  const _InfoRow({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.5), fontWeight: FontWeight.w600)),
        Text(value,
            style: TextStyle(
              fontSize: 14,
              color: valueColor ?? Colors.white,
              fontWeight: FontWeight.w700,
            )),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 4, height: 14, decoration: BoxDecoration(color: const Color(0xFF00F0FF), borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 8),
        Text(
          text.toUpperCase(),
          style: const TextStyle(
            fontFamily: 'Outfit',
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: Color(0xFF00F0FF),
            letterSpacing: 2.0,
          ),
        ),
      ],
    );
  }
}

