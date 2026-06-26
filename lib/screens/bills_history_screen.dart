import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class BillsHistoryScreen extends StatelessWidget {
  const BillsHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F5FB), // Light background matching image
      appBar: AppBar(
        backgroundColor: const Color(0xFFF4F5FB),
        elevation: 0,
        foregroundColor: Colors.black,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.receipt_long,
                  color: const Color(0xFF6246EA), // Purple-blue icon
                ),
                const SizedBox(width: 8),
                const Text(
                  'Bills History',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Container(
              height: 3,
              width: 100,
              decoration: BoxDecoration(
                color: const Color(0xFF6246EA),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildBillCard(
            context,
            month: 'January 2026',
            status: 'Paid',
            billNo: 'BILL10234',
            date: '05 Jan 2026',
            amount: '₹999',
            isPaid: true,
          ),
          const SizedBox(height: 16),
          _buildBillCard(
            context,
            month: 'December 2025',
            status: 'Paid',
            billNo: 'BILL10211',
            date: '05 Dec 2025',
            amount: '₹999',
            isPaid: true,
          ),
          const SizedBox(height: 16),
          _buildBillCard(
            context,
            month: 'November 2025',
            status: 'Pending',
            billNo: 'BILL10189',
            date: '05 Nov 2025',
            amount: '₹699',
            isPaid: false,
          ),
        ],
      ),
    );
  }

  Widget _buildBillCard(
    BuildContext context, {
    required String month,
    required String status,
    required String billNo,
    required String date,
    required String amount,
    required bool isPaid,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFCF8FF), // Very subtle pinkish-purple hint
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                month,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isPaid ? Colors.green.withOpacity(0.15) : Colors.orange.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: isPaid ? Colors.green.shade700 : Colors.orange.shade800,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildDetailColumn('Bill No', billNo),
              _buildDetailColumn('Date', date),
              _buildDetailColumn('Amount', amount),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton.icon(
                onPressed: () => _showBillDetails(
                  context,
                  month,
                  status,
                  billNo,
                  date,
                  amount,
                  isPaid,
                ),
                icon: const Icon(Icons.visibility, color: Color(0xFF6246EA), size: 18),
                label: const Text(
                  'View',
                  style: TextStyle(
                    color: Color(0xFF6246EA),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
              const SizedBox(width: 16),
              ElevatedButton.icon(
                onPressed: () => _downloadAndShowBill(
                  context,
                  month,
                  status,
                  billNo,
                  date,
                  amount,
                  isPaid,
                ),
                icon: const Icon(Icons.download, size: 18),
                label: const Text('Download'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6246EA),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailColumn(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  void _showBillDetails(
    BuildContext context,
    String month,
    String status,
    String billNo,
    String date,
    String amount,
    bool isPaid,
  ) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24.0),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Bill Details',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              _buildDetailRow('Month', month),
              const SizedBox(height: 12),
              _buildDetailRow('Bill No', billNo),
              const SizedBox(height: 12),
              _buildDetailRow('Date', date),
              const SizedBox(height: 12),
              _buildDetailRow('Amount', amount),
              const SizedBox(height: 12),
              _buildDetailRow(
                'Status',
                status,
                valueColor: isPaid ? Colors.green.shade700 : Colors.orange.shade800,
              ),
              if (!isPaid) ...[
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context); // Close the details sheet
                      _showPaymentOptions(context, amount);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6246EA),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Pay Now', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: valueColor ?? Colors.black87,
          ),
        ),
      ],
    );
  }

  void _showPaymentOptions(BuildContext context, String amount) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24.0),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pay $amount via',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(Icons.account_balance_wallet, color: Colors.blue),
                title: const Text('Google Pay', style: TextStyle(fontWeight: FontWeight.w600)),
                onTap: () {
                  _launchPaymentApp(context, 'gpay://upi/pay?pa=merchant@upi&pn=Merchant&am=${amount.replaceAll('₹', '').trim()}&cu=INR');
                },
              ),
              ListTile(
                leading: const Icon(Icons.payment, color: Colors.purple),
                title: const Text('PhonePe', style: TextStyle(fontWeight: FontWeight.w600)),
                onTap: () {
                  _launchPaymentApp(context, 'phonepe://pay?pa=merchant@upi&pn=Merchant&am=${amount.replaceAll('₹', '').trim()}&cu=INR');
                },
              ),
              ListTile(
                leading: const Icon(Icons.account_balance, color: Colors.green),
                title: const Text('Net Banking', style: TextStyle(fontWeight: FontWeight.w600)),
                onTap: () {
                  _launchPaymentApp(context, 'https://www.example.com/netbanking');
                },
              ),
              ListTile(
                leading: const Icon(Icons.credit_card, color: Colors.orange),
                title: const Text('Credit/Debit Card', style: TextStyle(fontWeight: FontWeight.w600)),
                onTap: () {
                  _launchPaymentApp(context, 'https://www.example.com/card_payment');
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Future<void> _launchPaymentApp(BuildContext context, String urlString) async {
    final Uri url = Uri.parse(urlString);
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not launch the payment app/url. It might not be installed.')),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error launching app: $e')),
        );
      }
    }
  }

  Future<void> _downloadAndShowBill(
    BuildContext context,
    String month,
    String status,
    String billNo,
    String date,
    String amount,
    bool isPaid,
  ) async {
    final doc = pw.Document();

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Center(
            child: pw.Column(
              mainAxisAlignment: pw.MainAxisAlignment.center,
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'BMG Mobile App - Bill Invoice',
                  style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
                ),
                pw.SizedBox(height: 30),
                pw.Text('Month: $month', style: const pw.TextStyle(fontSize: 18)),
                pw.SizedBox(height: 10),
                pw.Text('Bill No: $billNo', style: const pw.TextStyle(fontSize: 18)),
                pw.SizedBox(height: 10),
                pw.Text('Date: $date', style: const pw.TextStyle(fontSize: 18)),
                pw.SizedBox(height: 10),
                pw.Text('Amount: $amount', style: const pw.TextStyle(fontSize: 18)),
                pw.SizedBox(height: 10),
                pw.Text('Status: $status', style: pw.TextStyle(fontSize: 18, color: isPaid ? PdfColors.green : PdfColors.orange)),
                pw.SizedBox(height: 40),
                pw.Text(
                  'Thank you for using BMG Services!',
                  style: pw.TextStyle(fontSize: 16, fontStyle: pw.FontStyle.italic),
                ),
              ],
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => doc.save(),
      name: 'Bill_$billNo.pdf',
    );
  }
}
