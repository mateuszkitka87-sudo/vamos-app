import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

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
                "Cześć! Zarejestruj się, aby rozpocząć.",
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
                  hintText: 'Nazwa użytkownika',
                  hintStyle: GoogleFonts.poppins(),
                ),
              ),

              const SizedBox(height: 16),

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

              const SizedBox(height: 16),

              TextField(
                obscureText: true,

                decoration: InputDecoration(
                  hintText: 'Potwierdź hasło',
                  hintStyle: GoogleFonts.poppins(),
                ),
              ),

              const Spacer(),

              SizedBox(
                width: double.infinity,

                child: ElevatedButton(
                  onPressed: () {},

                  child: Text(
                    "Utwórz konto",
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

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
                      "Lub zarejestruj się przez",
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
                        child: Text(
                          "G",
                          style: GoogleFonts.poppins(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                          ),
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

              const SizedBox(height: 32),

              Center(
                child: RichText(
                  text: TextSpan(
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                    ),

                    children: const [

                      TextSpan(
                        text: 'Masz już konto? ',
                        style: TextStyle(
                          color: Colors.black,
                        ),
                      ),

                      TextSpan(
                        text: 'Zaloguj się',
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