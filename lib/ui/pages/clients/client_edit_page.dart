part of 'clients_datails_page.dart';

class _ClientEditPage extends StatelessWidget {
  final ClientsDetailsController controller;
  const _ClientEditPage({required this.controller});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppCopy.current.editClient)),
      body: Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(context).padding.bottom + 24,
        ),
        child: Obx(() {
          return SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: AppSpacing.md),
                TextField(
                  controller: controller.nameController,
                  decoration: InputDecoration(labelText: AppCopy.current.name, prefixIcon: Icon(Icons.person_outline)),
                ),
                SizedBox(height: AppSpacing.md),
                TextField(
                  controller: controller.emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(labelText: AppCopy.current.email, prefixIcon: Icon(Icons.alternate_email)),
                ),
                SizedBox(height: AppSpacing.md),
                TextField(
                  controller: controller.phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(labelText: AppCopy.current.phone, prefixIcon: Icon(Icons.phone_outlined)),
                ),
                SizedBox(height: AppSpacing.md),
                TextField(
                  controller: controller.passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: AppCopy.current.newPassword,
                    hintText: AppCopy.current.leaveBlankToKeepTheCurrentPassword,
                    prefixIcon: Icon(Icons.lock_outline),
                  ),
                ),
                SizedBox(height: AppSpacing.md),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => controller.pickExpirationDate(context),
                  child: InputDecorator(
                    decoration: InputDecoration(labelText: AppCopy.current.expirationDate, prefixIcon: Icon(Icons.event_outlined)),
                    child: Text(controller.formatDate(controller.expiresAt.value)),
                  ),
                ),
                SizedBox(height: AppSpacing.lg),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: controller.isSaving.value ? null : controller.saveClient,
                    icon: controller.isSaving.value
                        ? SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : Icon(Icons.save_outlined),
                    label: Text(controller.isSaving.value ? AppCopy.current.saving : AppCopy.current.saveChanges),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
