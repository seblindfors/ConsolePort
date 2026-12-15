local _, env = ...
-- Preserve access for other menu components.
env.SpecializationVisuals = CPMenuRingBackgroundMixin.SpecializationVisuals
env.GetSpecializationVisual = CPMenuRingBackgroundMixin.GetSpecializationVisual
