import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../BLOC/profile/profile_cubit.dart';
import '../../../BLOC/profile/profile_state.dart';
import '../../../shared_widgets/app_bottom_nav.dart';
import '../../../routes/app_routes.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Controllers for editing
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  // Controllers for password change
  final TextEditingController _currentPassController = TextEditingController();
  final TextEditingController _newPassController = TextEditingController();
  final TextEditingController _confirmPassController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _currentPassController.dispose();
    _newPassController.dispose();
    _confirmPassController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Agency Profile"),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: BlocConsumer<ProfileCubit, ProfileState>(
        listener: (context, state) {
          if (state.error != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.error!),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state.isLoading && state.profile == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.profile == null) {
            return const Center(child: Text("Failed to load profile"));
          }

          final profile = state.profile!;

          // Initialize controllers when not editing (or first load)
          if (!state.isEditing) {
            _nameController.text = profile.name;
            _phoneController.text = profile.phone;
            _addressController.text = profile.address;
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // --- Header Section ---
              Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundImage: profile.imageUrl != null
                          ? NetworkImage(profile.imageUrl!)
                          : null,
                      child: profile.imageUrl == null
                          ? const Icon(Icons.business, size: 50)
                          : null,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      profile.name,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    _buildRatingChip(profile.averageRating, profile.reviewsCount),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // --- Info Section ---
              _buildSectionTitle(context, "Agency Details"),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      if (state.isEditing) ...[
                        _buildTextField("Agency Name", _nameController),
                        const SizedBox(height: 12),
                        _buildTextField("Phone", _phoneController),
                        const SizedBox(height: 12),
                        _buildTextField("Address", _addressController),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () =>
                                  context.read<ProfileCubit>().cancelEditing(),
                              child: const Text("Cancel"),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: () {
                                context.read<ProfileCubit>().updateProfile(
                                      name: _nameController.text,
                                      phone: _phoneController.text,
                                      address: _addressController.text,
                                    );
                              },
                              child: state.isLoading
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2),
                                    )
                                  : const Text("Save"),
                            ),
                          ],
                        ),
                      ] else ...[
                        _buildInfoRow(Icons.email, "Email", profile.email),
                        const Divider(),
                        _buildInfoRow(Icons.phone, "Phone", profile.phone),
                        const Divider(),
                        _buildInfoRow(
                            Icons.location_on, "Address", profile.address),
                        const Divider(),
                        _buildInfoRow(Icons.verified, "License",
                            profile.licenseNumber ?? "N/A"),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                context.read<ProfileCubit>().startEditing(),
                            icon: const Icon(Icons.edit),
                            label: const Text("Edit Profile"),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // --- Statistics Section ---
              _buildSectionTitle(context, "Statistics"),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      context,
                      "Reviews",
                      "${profile.reviewsCount}",
                      Icons.star,
                      Colors.amber,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildStatCard(
                      context,
                      "Cars",
                      "5", // Mock value or fetch real count later
                      Icons.directions_car,
                      Colors.blue,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // --- Security Section ---
              _buildSectionTitle(context, "Security"),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      if (state.isChangingPassword) ...[
                        _buildTextField(
                            "Current Password", _currentPassController,
                            obscureText: true),
                        const SizedBox(height: 12),
                        _buildTextField("New Password", _newPassController,
                            obscureText: true),
                        const SizedBox(height: 12),
                        _buildTextField(
                            "Confirm New Password", _confirmPassController,
                            obscureText: true),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () => context
                                  .read<ProfileCubit>()
                                  .cancelChangingPassword(),
                              child: const Text("Cancel"),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: () async {
                                final success = await context
                                    .read<ProfileCubit>()
                                    .changePassword(
                                      currentPassword:
                                          _currentPassController.text,
                                      newPassword: _newPassController.text,
                                      confirmPassword:
                                          _confirmPassController.text,
                                    );
                                if (success) {
                                  _currentPassController.clear();
                                  _newPassController.clear();
                                  _confirmPassController.clear();
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                            "Password changed successfully"),
                                        backgroundColor: Colors.green,
                                      ),
                                    );
                                  }
                                }
                              },
                              child: state.isLoading
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2),
                                    )
                                  : const Text("Update Password"),
                            ),
                          ],
                        ),
                      ] else ...[
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.lock),
                          title: const Text("Change Password"),
                          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                          onTap: () => context
                              .read<ProfileCubit>()
                              .startChangingPassword(),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              
              // --- Logout ---
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.withOpacity(0.1),
                    foregroundColor: Colors.red,
                    elevation: 0,
                  ),
                  onPressed: () {
                    // Implement logout logic here
                  },
                  child: const Text("Log Out"),
                ),
              ),
              const SizedBox(height: 32),
            ],
          );
        },
      ),
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 3),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
    );
  }

  Widget _buildRatingChip(double rating, int count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.amber.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star, size: 18, color: Colors.amber),
          const SizedBox(width: 4),
          Text(
            "$rating ($count reviews)",
            style: const TextStyle(
              color: Colors.amber,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller,
      {bool obscureText = false}) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, String title, String value,
      IconData icon, Color color) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            Text(
              title,
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }
}
