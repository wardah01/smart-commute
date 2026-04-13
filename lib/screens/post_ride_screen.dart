import 'package:flutter/material.dart';
import 'package:smart_commute/theme/app_colors.dart';
import 'package:smart_commute/widgets/custom_button.dart';

class PostRideScreen extends StatefulWidget {
  static const String id = 'post_ride_screen';
  const PostRideScreen({super.key});

  @override
  State<PostRideScreen> createState() => _PostRideScreenState();
}

class _PostRideScreenState extends State<PostRideScreen> {

  int _seats = 1;
  final TextEditingController _dateController = TextEditingController();
final TextEditingController _timeController = TextEditingController();
final TextEditingController _priceController = TextEditingController();
final TextEditingController _seatsController = TextEditingController(text: "1");
final TextEditingController _notesController = TextEditingController();

// Date Picker Logic
Future<void> _selectDate(BuildContext context) async {
  DateTime? picked = await showDatePicker(
    context: context,
    initialDate: DateTime.now(),
    firstDate: DateTime.now(), // Prevents picking past dates
    lastDate: DateTime(2030),
  );
  if (picked != null) {
    setState(() {
      _dateController.text = "${picked.day}/${picked.month}/${picked.year}";
    });
  }
}

// Time Picker Logic
Future<void> _selectTime(BuildContext context) async {
  TimeOfDay? picked = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.now(),
  );
  if (picked != null) {
    setState(() {
      _timeController.text = picked.format(context);
    });
  }
}
void _incrementSeats() {
  if (_seats < 10) { // Practical limit for a car
    setState(() {
      _seats++;
      _seatsController.text = _seats.toString();
    });
  }
}

void _decrementSeats() {
  if (_seats > 1) { // Prevents 0 or negative seats
    setState(() {
      _seats--;
      _seatsController.text = _seats.toString();
    });
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Post a Ride",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [




                 Text(
                  "LEAVING FROM",
                  style: TextStyle(
                    color: AppColors.primary, // Secondary Slate
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                  const SizedBox(height: 6),
                TextFormField(
                  decoration: const InputDecoration(
                
                    hintText: 'City, street, or station',
                    prefixIcon: Icon(Icons.my_location),
                  ),
                ),

                const SizedBox(height: 15),

                Text(
                  "STOPOVERS (OPTIONAL)",
                  style: TextStyle(
                    color: AppColors.primary, // Secondary Slate
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  maxLines: 4, // Allows for a few lines of stops
                  keyboardType: TextInputType.multiline,

                  decoration: const InputDecoration(
                    hintText: "Add stopover destinations, one per line...",

                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                ),

                SizedBox(height: 15),




                 Text(
                  "GOING TO",
                  style: TextStyle(
                    color: AppColors.primary, // Secondary Slate
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                  const SizedBox(height: 6),
                TextFormField(
                  decoration: const InputDecoration(
            
                    hintText: 'Enter your destination',
                    prefixIcon: Icon(Icons.location_on),
                  ),
                ),
         SizedBox(height: 15),
Row(
  children: [
    // --- DATE FIELD ---
    Expanded(
      
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
           Text(
                  "DATE",
                  style: TextStyle(
                    color: AppColors.primary, // Secondary Slate
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
            const SizedBox(height: 6),
          TextFormField(
            controller: _dateController,
            readOnly: true, // User must use the picker
            onTap: () => _selectDate(context),
            decoration: InputDecoration(
           
              hintText: "Select Date",
              prefixIcon: const Icon(Icons.calendar_today, size: 18),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    ),
    
    const SizedBox(width: 16),

    // --- TIME FIELD ---
    Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

           Text(
                  "TIME",
                  style: TextStyle(
                    color: AppColors.primary, // Secondary Slate
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
            const SizedBox(height: 6),
          TextFormField(
            controller: _timeController,
            readOnly: true,
            onTap: () => _selectTime(context),
            decoration: InputDecoration(
           
              hintText: "Select Time",
              prefixIcon: const Icon(Icons.access_time, size: 18),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    ),
  ],
),
SizedBox(height: 15),
Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    const Text(
      "PRICE PER PASSENGER",
      style: TextStyle(
        fontSize: 11, 
        fontWeight: FontWeight.bold, 
        color: AppColors.primary, // Slate secondary
        letterSpacing: 1.5,
      ),
    ),
    const SizedBox(height: 6),
    TextFormField(
      controller: _priceController,
      keyboardType: TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        hintText: "Enter price (e.g., 5.00)",
        prefixIcon: const Icon(Icons.attach_money,),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
  ],
),
SizedBox(height: 15),
Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    const Text(
      "SEATS AVAILABLE",
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.bold,
        color: AppColors.primary, // Slate secondary
        letterSpacing: 1.5,
      ),
    ),
    const SizedBox(height: 6),
    TextFormField(
      controller: _seatsController,
      readOnly: true, // Prevents keyboard
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      decoration: InputDecoration(
       
        
        // Buttons calling the separate functions
        prefixIcon: IconButton(
          icon: const Icon(Icons.remove),
          onPressed: _decrementSeats,
        ),
        suffixIcon: IconButton(
          icon: const Icon(Icons.add),
          onPressed: _incrementSeats,
        ),
      ),
    ),
  ],
),
SizedBox(height: 15),
Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    const Text(
      "DRIVER'S NOTES (OPTIONAL)",
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.bold,
        color: AppColors.primary, // Slate secondary
        letterSpacing: 1.5,
      ),
    ),
    const SizedBox(height: 6),
    TextFormField(
      controller: _notesController,
      maxLines: 3,
      maxLength: 150, 
  
      decoration: InputDecoration(
        hintText: "e.g., Please be on time",
       
      ),
    ),
  ],
),
 const SizedBox(height: 32),

                CustomButton(text: "PUBLISH RIDE", onPressed: (){}),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
