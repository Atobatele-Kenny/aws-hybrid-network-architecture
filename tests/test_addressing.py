import ipaddress
import unittest

class AddressingTests(unittest.TestCase):
    def test_reference_networks_do_not_overlap(self):
        networks = [ipaddress.ip_network(f"10.{n}.0.0/16") for n in (10, 20, 30, 40)]
        for i, left in enumerate(networks):
            for right in networks[i + 1:]:
                self.assertFalse(left.overlaps(right))

    def test_aws_subnet_allocations(self):
        for n in (10, 20):
            parent = ipaddress.ip_network(f"10.{n}.0.0/16")
            subnets = list(parent.subnets(new_prefix=24))
            selected = [subnets[i] for i in (0, 1, 16, 17)]
            self.assertEqual(len(set(selected)), 4)
            self.assertTrue(all(s.subnet_of(parent) for s in selected))

if __name__ == "__main__":
    unittest.main()
