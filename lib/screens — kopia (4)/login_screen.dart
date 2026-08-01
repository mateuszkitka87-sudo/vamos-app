import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 32,
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },

                child: const Icon(
                  Icons.arrow_back,
                  size: 24,
                  color: Colors.black,
                ),
              ),

              const SizedBox(height: 32),

              Text(
                "Witaj ponownie! Miło znów Cię widzieć.",
                style: GoogleFonts.poppins(
                  fontSize: 30,
                  height: 1.3,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),

              const SizedBox(height: 40),

              TextField(
                decoration: InputDecoration(
                  hintText: 'Adres e-mail',
                  hintStyle: GoogleFonts.poppins(),
                ),
              ),

              const SizedBox(height: 16),

              TextField(
                obscureText: true,

                decoration: InputDecoration(
                  hintText: 'Hasło',
                  hintStyle: GoogleFonts.poppins(),
                ),
              ),

              const SizedBox(height: 12),

              Align(
                alignment: Alignment.centerRight,

                child: Text(
                  'Nie pamiętasz hasła?',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFFB85FE5),
                  ),
                ),
              ),

              const SizedBox(height: 40),

              Row(
                children: [

                  const Expanded(
                    child: Divider(
                      thickness: 1,
                      color: Color(0xFFE5E5E5),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),

                    child: Text(
                      "Lub zaloguj się przez",
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: const Color(0xFF8A8A8A),
                      ),
                    ),
                  ),

                  const Expanded(
                    child: Divider(
                      thickness: 1,
                      color: Color(0xFFE5E5E5),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              Row(
                children: [

                  Expanded(
                    child: Container(
                      height: 56,

                      decoration: BoxDecoration(
                        border: Border.all(
                          color: const Color(0xFFE5E5E5),
                        ),

                        borderRadius: BorderRadius.circular(4),
                      ),

                      child: Center(
                        child: Image.asset(
                          'assets/images/google.png',
                          height: 30,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 16),

                  Expanded(
                    child: Container(
                      height: 56,

                      decoration: BoxDecoration(
                        border: Border.all(
                          color: const Color(0xFFE5E5E5),
                        ),

                        borderRadius: BorderRadius.circular(4),
                      ),

                      child: const Center(
                        child: Icon(
                          Icons.apple,
                          size: 28,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const Spacer(),

              SizedBox(
                width: double.infinity,

                child: ElevatedButton(
                  onPressed: () {},

                  child: Text(
                    'Zaloguj się',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Center(
                child: RichText(
                  text: TextSpan(
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                    ),

                    children: const [

                      TextSpan(
                        text: 'Nie masz konta? ',
                        style: TextStyle(
                          color: Colors.black,
                        ),
                      ),

                      TextSpan(
                        text: 'Zarejestruj się',
                        style: TextStyle(
                          color: Color(0xFFB85FE5),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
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