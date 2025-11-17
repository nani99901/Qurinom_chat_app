import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qurinom_chat_app/core/constants.dart';
import 'package:qurinom_chat_app/presentation/blocs/auth/auth_bloc.dart';
import 'package:qurinom_chat_app/presentation/blocs/auth/auth_event.dart';
import 'package:qurinom_chat_app/presentation/blocs/auth/auth_state.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/services/api_service.dart';
import '../../core/token_storage.dart';
import 'chat_list_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String role = 'vendor';
  bool obscurePassword = true;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 28.0),
            child: BlocProvider(
              create: (_) => AuthBloc(authRepository: AuthRepository(api: ApiService())),
              child: BlocConsumer<AuthBloc, AuthState>(
                listener: (context, state) async {
                  if (state is AuthAuthenticated) {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (_) => ChatListPage(
                          userId: state.user.id,
                          token: state.user.token,
                        ),
                      ),
                    );
                  } else if (state is AuthFailure) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(state.message),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
                builder: (context, state) {
                  final isLoading = state is AuthLoading;
                  
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      
                      Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          color: AppConstants.appPrimary.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.chat_bubble_outline,
                          size: 48,
                          color: AppConstants.appPrimary,
                        ),
                      ),
                       SizedBox(height: 12),
                       Text(
                        'Qurinom Chat',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                        ),
                      ),
                      SizedBox(height: 28),
                      
                      Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            
                            TextFormField(
                              controller: emailController,
                              keyboardType: TextInputType.emailAddress,
                              decoration: InputDecoration(
                                prefixIcon: Icon(Icons.email_outlined),
                                labelText: 'E-mail',
                                hintText: 'you@company.com',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'Enter email';
                                }
                                if (!v.contains('@')) {
                                  return 'Enter a valid email';
                                }
                                return null;
                              },
                            ),
                            SizedBox(height: 16),
                            
                            TextFormField(
                              controller: passwordController,
                              obscureText: obscurePassword,
                              decoration: InputDecoration(
                                prefixIcon: Icon(Icons.lock_outline),
                                labelText: 'Password',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    obscurePassword
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      obscurePassword = !obscurePassword;
                                    });
                                  },
                                ),
                              ),
                              validator: (v) {
                                if (v == null || v.isEmpty) {
                                  return 'Enter password';
                                }
                                if (v.length < 3) {
                                  return 'Password too short';
                                }
                                return null;
                              },
                            ),
                            SizedBox(height: 16),
                            Container(
                              padding:  EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey.shade400),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                   Icon(Icons.person_outline, color: Colors.grey),
                                   SizedBox(width: 12),
                                   Text(
                                    'Role: ',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Spacer(),
                                  DropdownButton<String>(
                                    value: role,
                                    underline: SizedBox(),
                                    items: const [
                                      DropdownMenuItem(
                                        value: 'customer',
                                        child: Text('Customer'),
                                      ),
                                      DropdownMenuItem(
                                        value: 'vendor',
                                        child: Text('Vendor'),
                                      ),
                                    ],
                                    onChanged: (v) {
                                      setState(() {
                                        role = v ?? 'vendor';
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 22),
                            
                            
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  elevation: 3,
                                  backgroundColor: AppConstants.appPrimary,
                                ),
                                onPressed: isLoading
                                    ? null
                                    : () {
                                        if (!_formKey.currentState!.validate()) {
                                          return;
                                        }
                                        
                                        final email = emailController.text.trim();
                                        final pass = passwordController.text.trim();
                                        
                                        context.read<AuthBloc>().add(
                                              LoginRequested(
                                                email: email,
                                                password: pass,
                                                role: role,
                                              ),
                                            );
                                      },
                                child: isLoading
                                    ?  SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    :  Text(
                                        'Login',
                                        style: TextStyle(
                                          fontSize: 16,
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                              ),
                            ),
                             SizedBox(height: 16),
                            
                            TextButton.icon(
                              onPressed: isLoading
                                  ? null
                                  : () {
                                      emailController.text = 'swaroop.vass@gmail.com';
                                      passwordController.text = '@Tyrion99';
                                      role = 'vendor';
                                      setState(() {});
                                    },
                              icon:  Icon(Icons.file_copy_outlined),
                              label: Text('Fill sample credentials'),
                              style: TextButton.styleFrom(
                                foregroundColor: AppConstants.appPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}