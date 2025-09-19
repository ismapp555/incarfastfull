
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ConfirmAddressButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isLoading;
  final bool isEnabled;

  const ConfirmAddressButton({
    super.key, 
    required this.onPressed, 
    this.isLoading = false,
    this.isEnabled = true, // Default to enabled
  });

  @override
  Widget build(BuildContext context) {
    // The button is disabled if it's loading or explicitly disabled.
    final bool isDisabled = isLoading || !isEnabled;

    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        foregroundColor: Colors.black, // Text color
        backgroundColor: isDisabled ? Colors.grey[800] : const Color(0xFFB4F8C8), // Pistachio green or grey
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: isDisabled ? 0 : 5,
        minimumSize: const Size(double.infinity, 54), // Ensure it's wide
      ),
      // Use null for onPressed to disable the button
      onPressed: isDisabled ? null : onPressed,
      child: isLoading
          ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
              ),
            )
          : Text(
              'CONFIRMER', // Shorter, clearer text
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: isDisabled ? Colors.grey[600] : Colors.black,
              ),
            ),
    );
  }
}
