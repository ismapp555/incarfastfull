
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:incar_passenger/app/home/domain/vehicle_type.dart';

class VehicleSelectionWidget extends StatefulWidget {
  final List<VehicleType> vehicleTypes;
  final Function(int) onVehicleSelected;

  const VehicleSelectionWidget({
    super.key,
    required this.vehicleTypes,
    required this.onVehicleSelected,
  });

  @override
  VehicleSelectionWidgetState createState() => VehicleSelectionWidgetState();
}

class VehicleSelectionWidgetState extends State<VehicleSelectionWidget> {
  int? _selectedIndex;

  void resetSelection() {
    setState(() {
      _selectedIndex = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: widget.vehicleTypes.length,
        itemBuilder: (context, index) {
          final vehicle = widget.vehicleTypes[index];
          final isSelected = _selectedIndex == index;

          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedIndex = index;
              });
              widget.onVehicleSelected(index);
            },
            child: Container(
              width: 110,
              margin: const EdgeInsets.symmetric(horizontal: 8.0),
              decoration: BoxDecoration(
                color: isSelected ? vehicle.color.withOpacity(0.3) : Colors.grey[900],
                borderRadius: BorderRadius.circular(20), // Increased border radius
                border: Border.all(
                  color: isSelected ? vehicle.color : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Use Image.asset instead of Icon
                  Image.asset(
                    vehicle.imagePath,
                    height: 40,
                    width: 60,
                    // Provide a fallback in case the image fails to load
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(Icons.directions_car, color: Colors.white, size: 32);
                    },
                  ),
                  const SizedBox(height: 8),
                  Text(
                    vehicle.name,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '~€${vehicle.estimatedPrice.toStringAsFixed(2)}',
                    style: GoogleFonts.poppins(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
