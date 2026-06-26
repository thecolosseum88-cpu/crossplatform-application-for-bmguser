import 'package:flutter/material.dart';
import '../core/api_client.dart';
import '../core/string_utils.dart';
import '../models/plan_model.dart';
import '../services/plan_service.dart';
import 'fttx_plan_detail_screen.dart';
import 'fttx_plan_form_screen.dart';

class FttxPlansScreen extends StatefulWidget {
  const FttxPlansScreen({Key? key}) : super(key: key);

  @override
  State<FttxPlansScreen> createState() => _FttxPlansScreenState();
}

class _FttxPlansScreenState extends State<FttxPlansScreen> {
  final PlanService _planService = PlanService(ApiClient());
  List<PlanModel> _plans = [];
  bool _isLoading = true;
  String? _errorMessage;
  String searchText = '';

  @override
  void initState() {
    super.initState();
    _fetchPlans();
  }

  Future<void> _fetchPlans() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final result = await _planService.getPlans(limit: 50); // Fetch all for now
      setState(() {
        _plans = result['plans'] as List<PlanModel>;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = "Failed to load plans: ${e.toString()}";
        _isLoading = false;
      });
    }
  }

  // Helper to get a color for a plan based on its name/index
  Color _getPlanColor(int index) {
    List<Color> colors = [
      Colors.blue[50]!,
      Colors.green[50]!,
      Colors.purple[50]!,
      Colors.orange[50]!,
      Colors.teal[50]!,
      Colors.red[50]!,
      Colors.yellow[50]!,
      Colors.brown[50]!,
    ];
    return colors[index % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    final filteredPlans = _plans.where((plan) {
      final query = searchText.toLowerCase();
      final speedStr = '${plan.speedMbps.toInt()} Mbps';
      return plan.name.toLowerCase().contains(query) ||
          speedStr.toLowerCase().contains(query);
    }).toList();

    filteredPlans.sort((a, b) => a.speedMbps.compareTo(b.speedMbps));

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: Stack(
        children: [
          // Premium Geometric Background Pattern
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF0055A4).withOpacity(0.05),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 50,
            left: -50,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF43938E).withOpacity(0.05),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          CustomScrollView(
            slivers: [
              // Top Header Space
              SliverToBoxAdapter(child: SizedBox(height: 120)),

              // Search Section
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: TextField(
                      style: const TextStyle(color: Color(0xFF1E293B)),
                      decoration: InputDecoration(
                        hintText: 'Search high-speed plans...',
                        hintStyle: TextStyle(color: Colors.grey.shade400),
                        prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF0055A4)),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 18),
                      ),
                      onChanged: (value) => setState(() => searchText = value),
                    ),
                  ),
                ),
              ),

              // Plans Grid
              _isLoading
                  ? const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))
                  : _errorMessage != null
                      ? SliverFillRemaining(
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(_errorMessage!, style: const TextStyle(color: Colors.red)),
                                const SizedBox(height: 16),
                                ElevatedButton(onPressed: _fetchPlans, child: const Text("Retry")),
                              ],
                            ),
                          ),
                        )
                      : filteredPlans.isEmpty
                          ? const SliverFillRemaining(child: Center(child: Text("No plans found matching your search.")))
                          : SliverPadding(
                              padding: const EdgeInsets.all(20),
                              sliver: SliverGrid(
                                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 16,
                                  mainAxisSpacing: 16,
                                  childAspectRatio: 0.65,
                                ),
                                delegate: SliverChildBuilderDelegate(
                                  (context, index) {
                                    final plan = filteredPlans[index];
                                    final isPopular = plan.speedMbps >= 100;
                                    
                                    return _buildPremiumPlanCard(plan, isPopular);
                                  },
                                  childCount: filteredPlans.length,
                                ),
                              ),
                            ),
              const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
            ],
          ),
          // Fixed Header (Placed at the end of Stack for interactivity)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 120,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF003366), Color(0xFF0055A4)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
                boxShadow: [
                  BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4)),
                ],
              ),
              child: SafeArea(
                bottom: false,
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Expanded(
                      child: Text(
                        'FTTX Plans',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.refresh, color: Colors.white),
                      onPressed: _fetchPlans,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumPlanCard(PlanModel plan, bool isPopular) {
    final planMap = {
      'id': plan.id,
      'name': plan.name.toNormalCase(),
      'price': '₹${plan.amount.toInt()}/${plan.durationDays.toInt()} days',
      'speed': '${plan.speedMbps.toInt()} Mbps',
      'planObj': plan,
    };

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => FttxPlanFormScreen(plan: planMap),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: isPopular ? const Color(0xFF0055A4).withOpacity(0.15) : Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
          border: isPopular ? Border.all(color: const Color(0xFF0055A4).withOpacity(0.1), width: 1) : null,
        ),
        child: Stack(
          children: [
          if (isPopular)
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: const BoxDecoration(
                  color: Color(0xFF0055A4),
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(20),
                    bottomLeft: Radius.circular(20),
                  ),
                ),
                child: const Text(
                  'POPULAR',
                  style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Text(
                  plan.name.toNormalCase(),
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                    color: Color(0xFF1E293B),
                    letterSpacing: -0.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const Spacer(),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '${plan.speedMbps.toInt()}',
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF0F172A),
                        letterSpacing: -1.5,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      'Mbps',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF64748B),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    if (plan.unlimitedCalls) const Icon(Icons.phone_outlined, size: 12, color: Color(0xFF94A3B8)),
                    if (plan.iftv) Padding(padding: const EdgeInsets.only(left: 4), child: Icon(Icons.tv_rounded, size: 12, color: Color(0xFF94A3B8))),
                    if (plan.ottProviders.isNotEmpty) Padding(padding: const EdgeInsets.only(left: 4), child: Icon(Icons.star_rounded, size: 12, color: Colors.amber.shade700)),
                  ],
                ),
                const Spacer(),
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '₹${plan.amount.toInt()}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF0055A4),
                          ),
                        ),
                        Text(
                          '/${plan.durationDays.toInt()} Days',
                          style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8), fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0055A4),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 16),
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
}
