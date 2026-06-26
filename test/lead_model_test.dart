
import 'package:bmg_mobile_user_app/models/lead_model.dart';

void main() {
  print('--- Testing LeadModel.fromJson ---');

  // Case 1: Standard name and flat planId
  final json1 = {
    'name': 'John Doe',
    'planId': 'plan_123',
    'address': {'street': 'Main St', 'city': 'NY'}
  };
  final lead1 = LeadModel.fromJson(json1);
  print('Case 1: name="${lead1.name}", planId="${lead1.planId}", planName="${lead1.planName}"');

  // Case 2: firstName/lastName and plan_id
  final json2 = {
    'firstName': 'Jane',
    'lastName': 'Smith',
    'plan_id': 'plan_456',
    'address': {'street': 'Second St', 'city': 'LA'}
  };
  final lead2 = LeadModel.fromJson(json2);
  print('Case 2: name="${lead2.name}", planId="${lead2.planId}", planName="${lead2.planName}"');

  // Case 3: nested plan object and only firstName
  final json3 = {
    'firstName': 'Alice',
    'plan': {
      '_id': 'plan_789', 
      'name': 'Gold Plan',
      'speedMbps': 100
    },
    'address': {'street': 'Third St', 'city': 'SF'}
  };
  final lead3 = LeadModel.fromJson(json3);
  print('Case 3: name="${lead3.name}", planId="${lead3.planId}", planName="${lead3.planName}", speed="${lead3.planSpeed}"');

  // Case 4: Missing planId
  final json4 = {
    'name': 'Bob',
    'address': {'street': 'Fourth St', 'city': 'CHI'}
  };
  final lead4 = LeadModel.fromJson(json4);
  print('Case 4: name="${lead4.name}", planId="${lead4.planId}"');

  print('--- Verification Complete ---');
}
