enum UserRole { donor, ngo, deliveryPartner, farmers }

extension UserRoleExtension on UserRole {
  String get displayName {
    switch (this) {
      case UserRole.donor:
        return 'Donor / Food Receiver';
      case UserRole.ngo:
        return 'NGO';
      case UserRole.farmers:
        return 'Farmers';
      case UserRole.deliveryPartner:
        return 'Delivery Partner';
      
    }
  }
}
