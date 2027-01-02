# frozen_string_literal: true

require "minitest/autorun"
require "formula_installer"

# A major-only dependency must not admit a host below the binary's full minimum.
class C64devRequirementTest < Minitest::Test
  def setup
    path = (Pathname.new(__dir__)/"../Formula/c64dev.rb").realpath
    @formula = Formulary.from_contents("c64dev", path, path.read)
    @requirement = @formula.requirements.find { |req| req.class.name.end_with?("::C64devMacOSRequirement") }
  end

  def test_full_version_boundary
    refute_nil @requirement
    assert @requirement.fatal?
    refute @requirement.build?
    refute @requirement.test?
    original = OS::Mac.method(:full_version)
    { "26.0" => false, "26.5" => false, "26.5.0" => false,
      "26.5.1" => true, "26.6" => true, "27" => true }.each do |version, expected|
      OS::Mac.define_singleton_method(:full_version) { MacOSVersion.new(version) }
      assert_equal expected, @requirement.satisfied?, version
      assert_includes @requirement.message, "26.5.1"
      assert_includes @requirement.message, version
    end
  ensure
    OS::Mac.define_singleton_method(:full_version, original) if original
  end

  def test_bottle_and_source_installers_keep_the_fatal_requirement
    original = OS::Mac.method(:full_version)
    OS::Mac.define_singleton_method(:full_version) { MacOSVersion.new("26.5") }
    [{ force_bottle: true }, { build_from_source_formulae: [@formula.full_name] }].each do |options|
      @formula.force_bottle = false
      installer = FormulaInstaller.new(@formula, **options)
      assert_includes installer.runtime_requirements(@formula), @requirement
      unsatisfied = installer.expand_requirements
      assert_includes unsatisfied.fetch(@formula), @requirement
      capture_io do
        assert_raises(UnsatisfiedRequirements) { installer.check_requirements(unsatisfied) }
      end
    end
  ensure
    OS::Mac.define_singleton_method(:full_version, original) if original
  end
end
