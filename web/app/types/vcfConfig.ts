import type { Lightable } from "~/types/lights";
import type { staticType } from "~/types/static";
import type { soundType } from "~/types/sounds";
import type { Stage } from "~/types/stages";

export type vcfConfig = {
  /** counter for the ids of stages, patterns and flashes */
  flashID: number;
  configuration: {
    /**
     * The vehicle's spawn name. Not part of the XML: the resource reads the
     * model from the file name, so it becomes the name of the downloaded file.
     */
    model?: string | null;
    author: string | null;
    description: string | null;
    version: string | null;
    lightables: Lightable[];
    statics: staticType[];
    useServerSirens: boolean;
    sounds: soundType[];
    stages: Stage[];
  };
};
