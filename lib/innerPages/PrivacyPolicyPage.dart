import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Privacy & Policy',
          style: GoogleFonts.poppins(
            color: Colors.deepPurple,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.deepPurple),
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.2,
            colors: [
              Color(0xFFFDE8D4),
              Color(0xFFFAD5D5),
              Color(0xFFE4E0F5),
              Color(0xFFDEE6F6),
            ],
          ),
        ),
        padding: const EdgeInsets.fromLTRB(20, 100, 20, 20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _policyTitle("1. User Information"),
              _policyText(
                "We collect essential details like name, email, phone number, delivery address, and professional license (if applicable) to ensure secure transactions and deliveries of medical and laboratory chemicals.",
              ),

              _policyTitle("2. Chemical Compliance"),
              _policyText(
                "All chemicals listed and sold through our platform comply with applicable health and safety regulations, including local and international shipping standards for hazardous materials.",
              ),

              _policyTitle("3. Supplier Confidentiality"),
              _policyText(
                "Supplier information, including product formulations, pricing, and availability, is confidential and shared only with authorized parties to maintain marketplace integrity.",
              ),

              _policyTitle("4. Order & Payment Security"),
              _policyText(
                "All transactions are secured with encryption. We do not store card details on our servers. Orders are tracked and verified using secure internal systems.",
              ),

              _policyTitle("5. Third-Party Integrations"),
              _policyText(
                "We may integrate logistics, payment gateways, or verification partners. These entities follow industry privacy norms, and your data is shared only when absolutely necessary.",
              ),

              _policyTitle("6. Communication Consent"),
              _policyText(
                "By signing up, users agree to receive order updates, offers, and chemical safety alerts via SMS, email, or push notifications. You can opt out anytime from settings.",
              ),

              _policyTitle("7. Lab-Specific Safety Data"),
              _policyText(
                "We provide Material Safety Data Sheets (MSDS) for hazardous substances. It is the user’s responsibility to ensure proper handling and usage as per local lab compliance.",
              ),

              _policyTitle("8. Account Deletion"),
              _policyText(
                "Users can request permanent deletion of their account and associated data by contacting support@doctorxlab.com. Orders and transaction records may be retained for regulatory compliance.",
              ),

              _policyTitle("9. Policy Updates"),
              _policyText(
                "We may update our policy to reflect changes in regulations, chemical classification laws, or business operations. Updates will be notified within the app.",
              ),

              const SizedBox(height: 20),
              Center(
                child: Text(
                  "© 2025 DoctorX Lab Marketplace",
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.deepPurple[300],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Title Widget ---
  Widget _policyTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 6),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.deepPurple,
        ),
      ),
    );
  }

  // --- Text Widget ---
  Widget _policyText(String text) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 13,
        color: Colors.deepPurple[900],
        height: 1.5,
      ),
    );
  }
}
