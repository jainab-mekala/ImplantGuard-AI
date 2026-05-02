import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/patient_card.dart';
import '../../widgets/glass_container.dart';
import '../../widgets/custom_bottom_nav.dart';

class PatientsListScreen extends ConsumerStatefulWidget {
  const PatientsListScreen({super.key});

  @override
  ConsumerState<PatientsListScreen> createState() => _PatientsListScreenState();
}

class _PatientsListScreenState extends ConsumerState<PatientsListScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final patientsAsync = ref.watch(patientsStreamProvider);
    final query = ref.watch(searchQueryProvider);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0D0720), Color(0xFF1A0D3A)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('PATIENTS', style: Theme.of(context).textTheme.labelLarge),
                        Text('Registry', style: Theme.of(context).textTheme.displayMedium),
                      ],
                    ),
                    GlassContainer(
                      width: 48,
                      height: 48,
                      borderRadius: 14,
                      child: IconButton(
                        icon: const Icon(Icons.person_add_outlined, color: Color(0xFF00F0FF)),
                        onPressed: () => context.go('/patients/add'),
                      ),
                    ),
                  ],
                ),
              ),

              // Search bar
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                child: GlassContainer(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  borderRadius: 16,
                  opacity: 0.05,
                  child: TextField(
                    controller: _searchController,
                    onChanged: (v) => ref.read(searchQueryProvider.notifier).update(v),
                    decoration: InputDecoration(
                      hintText: 'Search by name or email...',
                      prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF00F0FF), size: 22),
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      suffixIcon: query.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close_rounded, color: Colors.white24, size: 20),
                              onPressed: () {
                                _searchController.clear();
                                ref.read(searchQueryProvider.notifier).update('');
                              },
                            )
                          : null,
                    ),
                  ),
                ),
              ),

              // Patient list
              Expanded(
                child: patientsAsync.when(
                  data: (allPatients) {
                    final patients = query.isEmpty
                        ? allPatients
                        : allPatients
                            .where((p) =>
                                p.fullName.toLowerCase().contains(query.toLowerCase()) ||
                                (p.email?.toLowerCase().contains(query.toLowerCase()) ?? false))
                            .toList();

                    if (patients.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.person_search_rounded,
                                size: 80, color: Colors.white.withOpacity(0.05)),
                            const SizedBox(height: 16),
                            Text(
                              query.isEmpty ? 'No patient records found' : 'No results for "$query"',
                              style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 16),
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                      itemCount: patients.length,
                      itemBuilder: (context, index) {
                        final patient = patients[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: PatientCard(
                            patient: patient,
                            onTap: () => context.go('/patients/${patient.id}'),
                          ),
                        );
                      },
                    );
                  },
                  loading: () => const Center(
                      child: CircularProgressIndicator(color: Color(0xFF00F0FF))),
                  error: (e, _) => Center(
                    child: Text('Error: $e',
                        style: const TextStyle(color: Color(0xFFFF4444))),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const CustomBottomNav(currentIndex: 1),
    );
  }
}

