import 'package:flutter/material.dart';
import '../models/plan_model.dart';
import '../core/string_utils.dart';
import 'fttx_plan_form_screen.dart';

class FttxPlanDetailScreen extends StatelessWidget {
  final Map<String, dynamic> plan;
  const FttxPlanDetailScreen({Key? key, required this.plan}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final PlanModel? planObj = plan['planObj'] as PlanModel?;
    
    // Construct features list from plan object
    final List<String> features = [];
    if (planObj != null) {
      features.add('${planObj.speedMbps.toInt()} Mbps High Speed');
      features.add('Validity: ${planObj.durationDays.toInt()} Days');
      if (planObj.dataLimitGB > 0) {
        features.add('Data Limit: ${planObj.dataLimitGB} GB');
      } else {
        features.add('Truly Unlimited Data');
      }
      if (planObj.unlimitedCalls) features.add('Unlimited Voice Calls');
      if (planObj.iftv) features.add('IFTV Subscription Included');
      if (planObj.freeRouterInstallation) features.add('Free Router Installation Included');
      
      if (planObj.ottProviders.isNotEmpty) {
        features.add('OTT: ${planObj.ottProviders.map((e) => e.toNormalCase()).join(", ")} Included');
      }
    } else {
      features.addAll([
        'Unlimited Data',
        'High Speed Fiber',
        '24/7 Support',
      ]);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(planObj?.name.toNormalCase() ?? plan['name']?.toString().toNormalCase() ?? 'Plan Detail'),
        backgroundColor: Colors.blueAccent,
      ),
      backgroundColor: const Color.fromARGB(255, 254, 254, 254),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Card(
                color: plan['color'] ?? Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                elevation: 10,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 28,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Icon(Icons.wifi, size: 60, color: Colors.blueAccent),
                      const SizedBox(height: 18),
                      Text(
                        planObj?.name.toNormalCase() ?? plan['name']?.toString().toNormalCase() ?? '',
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.speed, color: Colors.blueAccent, size: 22),
                          const SizedBox(width: 6),
                          Text(
                            plan['speed'] ?? '',
                            style: const TextStyle(
                              fontSize: 20,
                              color: Colors.blueAccent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        plan['desc'] ?? '',
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.black54,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green[50],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          plan['price'] ?? '',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Text(
                'Plan Features',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.blueAccent.shade700,
                ),
              ),
              const SizedBox(height: 12),
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 18,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: features
                        .map(
                          (feature) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6.0),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.check_circle,
                                  color: Colors.green,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    feature,
                                    style: const TextStyle(fontSize: 15),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => FttxPlanFormScreen(plan: plan),
                      ),
                    );
                  },
                  child: const Text(
                    'Buy Now',
                    style: TextStyle(fontSize: 20, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
