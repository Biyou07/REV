// User Model - Defines the user data structure
// Matches the database schema exactly
class User {
  constructor({
    id,
    first_name,
    last_name,
    email,
    password_hash,
    phone,
    role = "customer",
    license_number,
    created_at,
    updated_at,
  }) {
    this.id = id;
    this.first_name = first_name;
    this.last_name = last_name;
    this.email = email;
    this.password_hash = password_hash;
    this.phone = phone;
    this.role = role;
    this.license_number = license_number;
    this.created_at = created_at;
    this.updated_at = updated_at;
  }

  // Return user data without sensitive information (password)
  toJSON() {
    return {
      id: this.id,
      first_name: this.first_name,
      last_name: this.last_name,
      email: this.email,
      phone: this.phone,
      role: this.role,
      license_number: this.license_number,
      created_at: this.created_at,
      updated_at: this.updated_at,
    };
  }

  // Return minimal user info for JWT token
  toTokenPayload() {
    return {
      id: this.id,
      email: this.email,
      role: this.role,
    };
  }
}

module.exports = User;
