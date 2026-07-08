shader_type standard;

uniform vec3 albedo : source_color;
uniform float emission_energy : hint_range(0, 10) = 1.0;
uniform float pulse_speed : hint_range(0, 5) = 1.0;
uniform float flow_speed : hint_range(0, 5) = 1.0;

void fragment() {
    float pulse = (sin(TIME * pulse_speed) + 1.0) * 0.5;
    float flow = sin(UV.x * 10.0 + TIME * flow_speed) * cos(UV.y * 10.0 + TIME * flow_speed);
    
    ALBEDO = albedo;
    ROUGHNESS = 0.2;
    METALLIC = 0.5;
    
    vec3 emission_color = albedo * (0.5 + 0.5 * pulse + 0.2 * flow);
    EMISSION = emission_color * emission_energy;
}
