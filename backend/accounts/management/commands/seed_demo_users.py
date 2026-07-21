from django.core.management.base import BaseCommand
from django.contrib.auth import get_user_model
from companies.models import Company

User = get_user_model()


class Command(BaseCommand):
    help = 'Create demo users for FleetFlow'

    def handle(self, *args, **options):
        # Create or get demo company
        company, _ = Company.objects.get_or_create(
            name='FleetFlow Demo Corp',
            defaults={
                'address': 'Bole Road, Addis Ababa, Ethiopia',
                'phone': '+251 11 234 5678',
                'email': 'info@fleetflow-demo.com',
            }
        )
        self.stdout.write(self.style.SUCCESS(f'Company: {company.name}'))

        users = [
            {
                'username': 'admin',
                'password': 'admin12345',
                'email': 'admin@fleetflow.com',
                'first_name': 'Super',
                'last_name': 'Admin',
                'role': 'super_admin',
                'phone_number': '+251 91 100 0001',
            },
            {
                'username': 'manager',
                'password': 'manager123',
                'email': 'manager@fleetflow.com',
                'first_name': 'Dawit',
                'last_name': 'Tesfaye',
                'role': 'manager',
                'phone_number': '+251 91 200 0002',
            },
            {
                'username': 'driver1',
                'password': 'driver12345',
                'email': 'abebe@fleetflow.com',
                'first_name': 'Abebe',
                'last_name': 'Kebede',
                'role': 'driver',
                'phone_number': '+251 91 300 0003',
                'license_number': 'ET-DL-2024-001',
            },
            {
                'username': 'driver2',
                'password': 'driver12345',
                'email': 'fatima@fleetflow.com',
                'first_name': 'Fatima',
                'last_name': 'Hassan',
                'role': 'driver',
                'phone_number': '+251 91 300 0004',
                'license_number': 'ET-DL-2024-002',
            },
            {
                'username': 'driver3',
                'password': 'driver12345',
                'email': 'selam@fleetflow.com',
                'first_name': 'Selam',
                'last_name': 'Tesfaye',
                'role': 'driver',
                'phone_number': '+251 91 300 0005',
                'license_number': 'ET-DL-2024-003',
            },
        ]

        for data in users:
            password = data.pop('password')
            user, created = User.objects.get_or_create(
                username=data['username'],
                defaults={**data, 'company': company}
            )
            if created:
                user.set_password(password)
                user.save()
                status = self.style.SUCCESS('CREATED')
            else:
                status = self.style.WARNING('EXISTS')
            self.stdout.write(f'  {status}  {data["username"]:12s}  |  {data["role"]:15s}  |  {data["email"]}')

        self.stdout.write('')
        self.stdout.write(self.style.SUCCESS('=' * 60))
        self.stdout.write(self.style.SUCCESS('  Demo credentials ready!'))
        self.stdout.write(self.style.SUCCESS('=' * 60))
        self.stdout.write('')
        self.stdout.write('  MANAGER APP:')
        self.stdout.write('    Username: manager    Password: manager123')
        self.stdout.write('')
        self.stdout.write('  DRIVER APP:')
        self.stdout.write('    Username: driver1    Password: driver12345')
        self.stdout.write('    Username: driver2    Password: driver12345')
        self.stdout.write('    Username: driver3    Password: driver12345')
        self.stdout.write('')
        self.stdout.write('  ADMIN DASHBOARD (web):')
        self.stdout.write('    Username: admin      Password: admin12345')
        self.stdout.write('')
        self.stdout.write(self.style.SUCCESS('=' * 60))
