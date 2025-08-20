import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:rive/rive.dart' as rive;
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
     body: Stack(
       children:[
         Positioned(height:400, right: 0, bottom: 100, child: Image.asset("assets/images/spinal.png")),
         Positioned.fill(child: BackdropFilter(filter: ImageFilter.blur(sigmaX:20,sigmaY:10),child: SizedBox())),
         rive.RiveAnimation.asset("assets/rive/shapes.riv"),
         Positioned.fill(child: BackdropFilter(filter: ImageFilter.blur(sigmaX:30,sigmaY:30),child: SizedBox())),
         SafeArea(
           child: Column(
             children:
             [
               Text('Learn Design & build',style: TextStyle(fontSize: 60,height: 1.2,),),
               const SizedBox(height: 16),
               Text("Don\t skip design. Learn design and build apps in Flutter with practice.",textAlign: TextAlign.start),
               const SizedBox(height: 64),
               AnimatedSubmitButton()

               ]
           ),
         )

       ],
     ),
    );
  }
}



class AnimatedSubmitButton extends StatefulWidget {
  const AnimatedSubmitButton({super.key});

  @override
  State<AnimatedSubmitButton> createState() => _AnimatedSubmitButtonState();
}

class _AnimatedSubmitButtonState extends State<AnimatedSubmitButton> with TickerProviderStateMixin {
  bool isTapped = false;
  late AnimationController _fillController;
  late Animation<double> _fillAnimation;

  @override
  void initState() {
    super.initState();

    _fillController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _fillAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fillController, curve: Curves.easeInOut),
    );
  }

  void _onTap() async {
    setState(() {
      isTapped = true;
    });
    _fillController.forward();

    await Future.delayed(const Duration(milliseconds: 100));

    // Optional: Reset back after a delay
    await Future.delayed(const Duration(milliseconds: 700));
    _fillController.reverse();
    setState(() {
      isTapped = false;
    });
  }

  @override
  void dispose() {
    _fillController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isTapped ? null : _onTap,
      child: Container(
        width: 220,
        height: 60,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(50),
          border: Border.all(color: Colors.blue, width: 2),
        ),
        child: Stack(
          children: [
            // Background fill
            AnimatedBuilder(
              animation: _fillAnimation,
              builder: (context, child) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(50),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    widthFactor: _fillAnimation.value,
                    child: Container(
                      width: double.infinity,
                      height: double.infinity,
                      color: Colors.blue,
                    ),
                  ),
                );
              },
            ),

            // Text and icon
            Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: isTapped
                    ? const Icon(Icons.check, color: Colors.white, key: ValueKey('icon'))
                    : const Text(
                  'Submit',
                  key: ValueKey('text'),
                  style: TextStyle(color: Colors.blue, fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
