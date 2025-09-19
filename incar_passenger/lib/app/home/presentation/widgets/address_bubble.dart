
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AddressBubble extends StatelessWidget {
  final String address;
  final bool isLoading;
  final VoidCallback? onTap; // Callback for tap events

  const AddressBubble({
    super.key, 
    required this.address, 
    this.isLoading = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap, // Disable tap during loading
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              spreadRadius: 2,
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.location_on,
              color: Color(0xFFB4F8C8),
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: isLoading
                  ? const SizedBox(
                      height: 18, 
                      width: 18, 
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.black54),
                      ),
                    )
                  : Text(
                      address,
                      style: GoogleFonts.poppins(
                        color: Colors.black87,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
            ),
            // Show a chevron to indicate it's tappable
            if (onTap != null && !isLoading)
              const Icon(Icons.arrow_forward_ios, color: Colors.black54, size: 16),
          ],
        ),
      ),
    );
  }
}
