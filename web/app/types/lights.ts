export type lightableType = "extra" | "misc";
export type Color = "blue" | "amber" | "red" | "green" | "white";
export type numericalLightableId =
  1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12;
export type letterLightableId =
  | "a"
  | "b"
  | "c"
  | "d"
  | "e"
  | "f"
  | "g"
  | "h"
  | "i"
  | "j"
  | "k"
  | "l"
  | "m"
  | "n"
  | "o"
  | "p"
  | "q"
  | "r"
  | "s"
  | "t"
  | "u"
  | "v"
  | "w"
  | "x"
  | "y"
  | "z";
export type Lightable = {
  type: lightableType;
  id: numericalLightableId | letterLightableId;
  enabled: boolean;
  allowEnv: boolean;
  color: Color | null;
  /** moves the env light's reflection; only used when allowEnv is on */
  offsetX?: number;
  offsetY?: number;
  offsetZ?: number;
  /** where the lamp is, from the vehicle centre; unset uses the model's bone */
  positionX?: number;
  positionY?: number;
  positionZ?: number;
  /** shines one way instead of all around; "rotate" turns like a beacon */
  direction?: Direction;
  /** turns per minute of a "rotate" reflection (resource default 140) */
  rotationSpeed?: number;
  /** bone the "rotate" reflection follows, e.g. siren19 */
  rotateWith?: string;
};
export const directions = ["front", "rear", "left", "right", "rotate"] as const;
export type Direction = (typeof directions)[number];
